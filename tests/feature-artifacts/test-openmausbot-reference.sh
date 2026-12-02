#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
# shellcheck source=lib.sh
. "$SCRIPT_DIR/lib.sh"

SKILL="$REPO_ROOT/skills/zed-mode/SKILL.md"
REF="$REPO_ROOT/skills/zed-mode/references/openmausbot-tools.md"
REPLY="$REPO_ROOT/skills/zed-mode/references/writing-the-reply.md"

if [ -f "$REF" ]; then
  echo "  [PASS] openmausbot-tools.md exists"
else
  echo "  [FAIL] openmausbot-tools.md exists"
  echo "    expected file: $REF"
  FAILURES=$((FAILURES + 1))
fi

check "SKILL.md lists the OpenMausBot reference" "$SKILL" 'references/openmausbot-tools.md'
check "SKILL.md announces in the partner's language" "$SKILL" "in your human partner's language"
check "reference: detection by coordinate_bots" "$REF" '`coordinate_bots`'
check "reference: one new thread per task" "$REF" 'thread: "new"'
check "reference: never dispatches the zed agent" "$REF" 'Never dispatch `text2prod:zed`'
check "reference: brief names its five parts" "$REF" 'goal, the context the teammate needs, the output format to return, a done-when condition, and the limits'
check "reference: harness reply style wins" "$REF" "The harness's reply style wins"
check "writing-the-reply: harness style outranks the rules" "$REPLY" "the harness's reply style win over any rule here"

finish "OpenMausBot reference wiring"
