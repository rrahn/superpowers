#!/usr/bin/env bash
# Runs clang-tidy on the lines changed against a base commit and fails only on findings of the
# checks configured in .clang-tidy.
#
# Usage: tidy_changed_lines.sh <base-commit> <build-dir> <clang-tidy-runner...>
#   e.g. tidy_changed_lines.sh "$(git merge-base origin/main HEAD)" build/unit uvx --from clang-tidy==23.1.6
#
# Why not clang-tidy-diff.py:
#   - In a header-only library a changed header has no compile command. Headers are analysed
#     through the test translation units and through one generated TU per changed header
#     (needs python3), so headers no test includes are still checked.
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
headers=()
while IFS= read -r file; do
    [ -n "$file" ] && headers+=("$file")
done <<< "$(grep '\.hpp$' <<< "$changed" || true)"

# Changed sources, plus every test TU when a header changed (they instantiate its templates).
candidates=$(grep '\.cpp$' <<< "$changed" || true)
if [ "${#headers[@]}" -gt 0 ]; then
    candidates=$(printf '%s\n%s\n' "$candidates" "$(git ls-files "$test_glob")" | sort -u)
fi
sources=()
while IFS= read -r file; do
    [ -n "$file" ] && sources+=("$PWD/$file")
done <<< "$candidates"

# Test TUs may not include every changed header, so each changed header also gets its own TU,
# compiled with the flags of a test TU.
db_dir=$build_dir
if [ "${#headers[@]}" -gt 0 ]; then
    db_dir=$build_dir/guardrails_tidy
    generated=$(python3 - "$build_dir" "$db_dir" "$test_glob" "${headers[@]}" <<'PY'
import fnmatch, json, os, pathlib, sys

build_dir, db_dir, test_glob, headers = sys.argv[1], pathlib.Path(sys.argv[2]), sys.argv[3], sys.argv[4:]
root = os.getcwd()
db = json.loads(pathlib.Path(build_dir, "compile_commands.json").read_text())

def source(entry):
    return os.path.normpath(os.path.join(entry["directory"], entry["file"]))

template = next((e for e in db if fnmatch.fnmatch(os.path.relpath(source(e), root), test_glob)), None)
if template is None:
    sys.exit(f"tidy: no TU matching {test_glob} in compile_commands.json to borrow flags from")
db_dir.mkdir(exist_ok=True)
for header in headers:
    tu = (db_dir / (header.replace("/", "__") + ".cpp")).resolve()
    tu.write_text(f'#include "{root}/{header}"\n')
    entry = {k: v for k, v in template.items() if k != "output"}
    if "arguments" in entry:
        entry["arguments"] = [str(tu) if a == template["file"] else a for a in entry["arguments"]]
    else:
        entry["command"] = entry["command"].replace(template["file"], str(tu))
    entry["file"] = str(tu)
    db.append(entry)
    print(tu)
(db_dir / "compile_commands.json").write_text(json.dumps(db))
PY
)
    while IFS= read -r tu; do
        sources+=("$tu")
    done <<< "$generated"
fi

if [ "${#sources[@]}" -eq 0 ]; then
    echo "tidy: no translation units to analyse."
    exit 0
fi

echo "tidy: ${#sources[@]} translation unit(s), line filter: $line_filter"
set +e
output=$("${runner[@]}" run-clang-tidy.py -quiet -p "$db_dir" -j 0 \
    -line-filter="$line_filter" -extra-arg=-Wno-error -extra-arg=-ferror-limit=0 \
    "${sources[@]}" 2>&1)
status=$?
set -e

findings=$(grep -E "(warning|error): .* \\[($families)-[a-z-]+" <<< "$output" | sort -u || true)
compile_errors=$(grep -c 'clang-diagnostic-error' <<< "$output" || true)

# A non-zero exit is expected only for findings or ignored compile errors; anything else
# (tool missing, bad config, crash) fails the check.
unexpected=false
if [ "$status" -ge 126 ]; then
    unexpected=true
elif [ "$status" -ne 0 ] && [ -z "$findings" ] && [ "$compile_errors" -eq 0 ]; then
    unexpected=true
fi
if [ "$unexpected" = true ]; then
    tail -20 <<< "$output"
    echo "tidy: clang-tidy failed (exit $status)."
    exit "$status"
fi
if [ "$compile_errors" -gt 0 ]; then
    echo "tidy: note: ignored $compile_errors clang compile error(s); the build compiler gates compilation."
fi
if [ -n "$findings" ]; then
    echo "$findings"
    exit 1
fi
echo "tidy: no findings on changed lines."
