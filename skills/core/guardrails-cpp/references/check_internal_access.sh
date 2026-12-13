#!/usr/bin/env bash
# Fails if a test reaches implementation details (`detail::` or a `::_name`) without an entry in the
# allowlist, or if an entry no longer needs to be there.
# Allowlist format: `<path> <reason>` per line; `#` comments.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
allowlist=${GUARDRAILS_ALLOWLIST:-test/guardrails/internal_access_allowlist.txt}
test_dir=${GUARDRAILS_TEST_DIR:-test/unit}
pattern=${GUARDRAILS_INTERNAL_PATTERN:-'(\bdetail[[:space:]]*::|::[[:space:]]*_[a-z])'}

missing_reason=$(awk '!/^[[:space:]]*(#|$)/ && NF < 2 {print FILENAME ":" FNR ": " $1}' "$allowlist")
if [ -n "$missing_reason" ]; then
    echo "error: allowlist entries need a reason after the path:"
    echo "$missing_reason" | sed 's/^/    /'
    exit 1
fi
allowed=$(awk '!/^[[:space:]]*(#|$)/ {print $1}' "$allowlist" | sort -u)
using=$(git ls-files "$test_dir/*.cpp" "$test_dir/*.hpp" | xargs grep -lE "$pattern" | sort -u || true)

status=0
for file in $(comm -13 <(echo "$allowed") <(echo "$using")); do
    echo "error: $file reaches implementation details; test the public interface or add it to $allowlist with a reason:"
    grep -nE "$pattern" "$file" | sed 's/^/    /'
    status=1
done
for file in $(comm -23 <(echo "$allowed") <(echo "$using")); do
    echo "error: $file is in $allowlist but no longer reaches implementation details; remove the entry."
    status=1
done
[ "$status" -eq 0 ] && echo "internal access: $(echo "$using" | grep -c .) allow-listed test(s), no new ones."
exit "$status"
