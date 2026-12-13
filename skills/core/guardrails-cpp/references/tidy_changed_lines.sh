#!/usr/bin/env bash
# Runs clang-tidy on the lines changed against a base commit and fails only on findings of the
# checks configured in .clang-tidy.
#
# Usage: tidy_changed_lines.sh <base-commit> <build-dir> <clang-tidy-runner...>
#   e.g. tidy_changed_lines.sh "$(git merge-base origin/main HEAD)" build/unit uvx --from clang-tidy==23.1.6
#
# Why not clang-tidy-diff.py:
#   - In a header-only library a changed header has no compile command. Headers are analysed
#     through the test translation units that include them.
#   - If clang cannot compile code that gcc accepts, clang-tidy exits non-zero on every run. This
#     script ignores clang's own compile errors and fails on check findings only.
#   - Compile flags with -Werror turn warnings into errors that bypass -line-filter.
set -euo pipefail

base=$1
build_dir=$2
shift 2
runner=("$@")
read -r -a dirs <<< "${GUARDRAILS_SOURCE_DIRS:-include test/unit}"
test_glob=${GUARDRAILS_TEST_GLOB:-test/unit/*_test.cpp}
families=${GUARDRAILS_TIDY_FAMILIES:-bugprone|modernize|readability}

cd "$(git rev-parse --show-toplevel)"

diff=$(git diff -U0 "$base" -- "${dirs[@]}")
if [ -z "$diff" ]; then
    echo "tidy: no changed C++ lines."
    exit 0
fi

# {"name": "<path>", "lines": [[first, last], ...]} for every changed .cpp/.hpp file.
line_filter=$(awk '
    /^\+\+\+ b\// { file = substr($0, 7); keep = (file ~ /\.(cpp|hpp)$/); next }
    /^@@/ && keep {
        split($3, range, ",");
        first = substr(range[1], 2); count = (2 in range) ? range[2] : 1;
        if (count == 0) next;
        ranges[file] = ranges[file] sep[file] "[" first "," first + count - 1 "]"; sep[file] = ",";
    }
    END {
        out = "";
        for (f in ranges) { out = out (out == "" ? "" : ",") "{\"name\":\"" f "\",\"lines\":[" ranges[f] "]}" }
        print "[" out "]";
    }' <<< "$diff")

if [ "$line_filter" = "[]" ]; then
    echo "tidy: no changed C++ lines."
    exit 0
fi

changed=$(git diff --name-only "$base" -- "${dirs[@]}")
if grep -q '\.hpp$' <<< "$changed"; then
    candidates=$(git ls-files "$test_glob")
else
    candidates=$(grep '\.cpp$' <<< "$changed" || true)
fi
sources=()
while IFS= read -r file; do
    [ -n "$file" ] && sources+=("$PWD/$file")
done <<< "$candidates"
if [ "${#sources[@]}" -eq 0 ]; then
    echo "tidy: no translation units to analyse."
    exit 0
fi

echo "tidy: ${#sources[@]} translation unit(s), line filter: $line_filter"
output=$("${runner[@]}" run-clang-tidy.py -quiet -p "$build_dir" -j 0 \
    -line-filter="$line_filter" -extra-arg=-Wno-error -extra-arg=-ferror-limit=0 \
    "${sources[@]}" 2>&1 || true)

findings=$(grep -E "(warning|error): .* \\[($families)-[a-z-]+" <<< "$output" | sort -u || true)
compile_errors=$(grep -c 'clang-diagnostic-error' <<< "$output" || true)

if [ "$compile_errors" -gt 0 ]; then
    echo "tidy: note: ignored $compile_errors clang compile error(s); the build compiler gates compilation."
fi
if [ -n "$findings" ]; then
    echo "$findings"
    exit 1
fi
echo "tidy: no findings on changed lines."
