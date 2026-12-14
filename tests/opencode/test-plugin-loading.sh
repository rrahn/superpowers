#!/usr/bin/env bash
# Test: Plugin Loading
# Verifies that the superpowers plugin loads correctly in OpenCode
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== Test: Plugin Loading ==="

# Source setup to create isolated environment
source "$SCRIPT_DIR/setup.sh"

# Trap to cleanup on exit
trap cleanup_test_env EXIT

plugin_link="$OPENCODE_CONFIG_DIR/plugins/superpowers.js"

# Test 1: Verify plugin file exists and is registered
echo "Test 1: Checking plugin registration..."
if [ -L "$plugin_link" ]; then
    echo "  [PASS] Plugin symlink exists"
else
    echo "  [FAIL] Plugin symlink not found at $plugin_link"
    exit 1
fi

# Verify symlink target exists
if [ -f "$(readlink -f "$plugin_link")" ]; then
    echo "  [PASS] Plugin symlink target exists"
else
    echo "  [FAIL] Plugin symlink target does not exist"
    exit 1
fi

# Test 2: Verify skills directory is populated
echo "Test 2: Checking skills directory..."
skill_count=$(find "$SUPERPOWERS_SKILLS_DIR" -name "SKILL.md" | wc -l)
if [ "$skill_count" -gt 0 ]; then
    echo "  [PASS] Found $skill_count skills"
else
    echo "  [FAIL] No skills found in $SUPERPOWERS_SKILLS_DIR"
    exit 1
fi

# Test 3: Check core rules exist for bootstrap injection
echo "Test 3: Checking core rules..."
if [ -f "$SUPERPOWERS_SKILLS_DIR/core/RULES.md" ]; then
    echo "  [PASS] Core rules exist"
else
    echo "  [FAIL] Core rules not found"
    exit 1
fi

# Test 4: Verify plugin JavaScript syntax (basic check)
echo "Test 4: Checking plugin JavaScript syntax..."
if node --check "$SUPERPOWERS_PLUGIN_FILE" 2>/dev/null; then
    echo "  [PASS] Plugin JavaScript syntax is valid"
else
    echo "  [FAIL] Plugin has JavaScript syntax errors"
    exit 1
fi

# Test 5: Verify bootstrap no longer forces using-superpowers
echo "Test 5: Checking bootstrap uses core rules..."
if grep -q 'using-superpowers\|EXTREMELY_IMPORTANT' "$SUPERPOWERS_PLUGIN_FILE"; then
    echo "  [FAIL] Plugin still bootstraps using-superpowers"
    exit 1
else
    echo "  [PASS] Plugin does not force the old bootstrap"
fi

# Test 5b: Keep the old onboarding skill manually invocable, not automatic.
using_skill="$REPO_ROOT/skills/superpowers/using-superpowers/SKILL.md"
if ! sed -n '1,6p' "$using_skill" | grep -q '^disable-model-invocation: true$'; then
    echo "  [FAIL] using-superpowers can still auto-invoke"
    exit 1
fi

# Test 6: Verify personal test skill was created
echo "Test 6: Checking test fixtures..."
if [ -f "$OPENCODE_CONFIG_DIR/skills/personal-test/SKILL.md" ]; then
    echo "  [PASS] Personal test skill fixture created"
else
    echo "  [FAIL] Personal test skill fixture not found"
    exit 1
fi

# Test 7: Verify OpenCode injects RULES.md without the old bootstrap.
echo "Test 7: Checking injected core rules..."
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { pathToFileURL } from 'node:url';

const { SuperpowersPlugin } = await import(
  pathToFileURL(process.env.SUPERPOWERS_PLUGIN_FILE).href
);
const plugin = await SuperpowersPlugin({ client: {}, directory: process.cwd() });
const output = {
  messages: [{
    info: { role: 'user' },
    parts: [{ type: 'text', text: 'original request' }],
  }],
};
await plugin['experimental.chat.messages.transform']({}, output);
const injected = output.messages[0].parts[0].text;
assert.match(injected, /<CORE_RULES>/);
assert.match(injected, /Wait for\s+approval before coding/);
assert.match(injected, /OpenCode's native `skill` tool/);
assert.doesNotMatch(injected, /using-superpowers|must invoke.*skill/i);
JS

# Test 8: Verify the session hook emits the rules in each harness payload.
echo "Test 8: Checking session hook payloads..."
assert_hook_context() {
    local platform="$1"
    local output="$2"
    HOOK_OUTPUT="$output" HOOK_PLATFORM="$platform" node --input-type=module <<'JS'
import assert from 'node:assert/strict';

const payload = JSON.parse(process.env.HOOK_OUTPUT);
const context = process.env.HOOK_PLATFORM === 'cursor'
  ? payload.additional_context
  : process.env.HOOK_PLATFORM === 'claude'
    ? payload.hookSpecificOutput?.additionalContext
    : payload.additionalContext;
assert.match(context, /<CORE_RULES>/);
assert.match(context, /Wait for\s+approval before coding/);
assert.doesNotMatch(context, /using-superpowers|must invoke.*skill/i);
JS
}
assert_hook_context cursor "$(env CURSOR_PLUGIN_ROOT="$REPO_ROOT" CLAUDE_PLUGIN_ROOT= COPILOT_CLI= "$REPO_ROOT/hooks/session-start")"
assert_hook_context claude "$(env CURSOR_PLUGIN_ROOT= CLAUDE_PLUGIN_ROOT="$REPO_ROOT" COPILOT_CLI= "$REPO_ROOT/hooks/session-start")"
assert_hook_context copilot "$(env CURSOR_PLUGIN_ROOT= CLAUDE_PLUGIN_ROOT= COPILOT_CLI=1 "$REPO_ROOT/hooks/session-start")"

echo ""
echo "=== All plugin loading tests passed ==="
