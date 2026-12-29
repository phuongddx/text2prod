#!/usr/bin/env bash
# Static wiring test: the router's playbook table, the playbook files, and the skills they name agree.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
# shellcheck source=../feature-artifacts/lib.sh
. "$REPO_ROOT/tests/feature-artifacts/lib.sh"

BOOTSTRAP="$REPO_ROOT/skills/zed-mode/SKILL.md"
PLAYBOOKS="$REPO_ROOT/skills/zed-mode/playbooks"
CODEX="$REPO_ROOT/skills/zed-mode/references/codex-tools.md"

check "router section present" "$BOOTSTRAP" "## Playbooks"
check "router copies steps verbatim" "$BOOTSTRAP" "copied verbatim"
check "router documents the skip marker" "$BOOTSTRAP" "skip: <one-line reason>"
check "router names the session's task tool" "$BOOTSTRAP" "the session's task tool (\`TodoWrite\`, \`TaskCreate\`, or \`update_plan\`)"
check "autonomy section present" "$BOOTSTRAP" "## Autonomy"
check "always-pause list present" "$BOOTSTRAP" "force-push to shared branches"
check "autonomy keeps skill approval gates" "$BOOTSTRAP" "Approval gates inside a skill still stop for your human partner"
check "codex reference notes update_plan opt-in" "$CODEX" "tools.update_plan.enabled = true"

bug_case="$REPO_ROOT/plugin-evals/router-opens-playbook"
check "bug report permits TaskCreate" "$bug_case/prompt.md" "TaskCreate"
check "bug report permits TodoWrite" "$bug_case/prompt.md" "TodoWrite"
check "bug report grades playbook selection" "$bug_case/graders/reads-playbook.md" 'zed-mode/playbooks/bug-fix\.md'
check "bug report scores debugging in both arms" "$bug_case/graders/skill-fired.md" "arm: both"

# The Claude trace includes the same step text in a Read result and in assistant actions.
node - "$bug_case/graders/step-list.md" "$PLAYBOOKS/bug-fix.md" <<'JS'
const assert = require('node:assert/strict');
const fs = require('node:fs');
const grader = fs.readFileSync(process.argv[2], 'utf8');
const playbook = fs.readFileSync(process.argv[3], 'utf8');
const pattern = new RegExp(grader.match(/^pattern: '(.*)'$/m)[1]);
const steps = [...playbook.matchAll(/^\d+\. (.+)$/gm)].map(match => match[1]);
const message = (type, part) => JSON.stringify({ type, message: { content: [part] } });
const call = (name, input) => message('assistant', { type: 'tool_use', name, input });
const tasks = steps.map(subject => call('TaskCreate', { subject }));
const list = steps.map((step, index) => `${index + 1}. ${step}`).join('\n');

assert.match(tasks.join('\n'), pattern);
assert.match(call('TodoWrite', { todos: steps.map(content => ({ content })) }), pattern);
assert.match(message('assistant', { type: 'text', text: list }), pattern);
assert.doesNotMatch(tasks[0], pattern);
assert.doesNotMatch([tasks[0], tasks[5]].join('\n'), pattern);
assert.doesNotMatch([tasks[0], tasks[1], tasks[3], tasks[2], ...tasks.slice(4)].join('\n'), pattern);
assert.doesNotMatch(message('assistant', { type: 'text', text: '1. ' + steps[0] + '\n6. ' + steps[5] }), pattern);
assert.doesNotMatch(message('user', { type: 'tool_result', content: playbook }), pattern);
assert.doesNotMatch(call('Skill', { skill: 'systematic-debugging', args: list }), pattern);
JS

names="$(sed -nE 's/^\| `([a-z-]+)` \|.*$/\1/p' "$BOOTSTRAP" | sort -u)"
name_count="$(printf '%s\n' "$names" | grep -c . || true)"
if [[ "$name_count" -ge 26 ]]; then
  echo "  [PASS] playbook table lists at least 26 playbooks ($name_count)"
else
  echo "  [FAIL] playbook table lists at least 26 playbooks (found $name_count)"
  FAILURES=$((FAILURES + 1))
fi

words="$(wc -w <"$BOOTSTRAP" | tr -d ' ')"
if [[ "$words" -le 1320 ]]; then
  echo "  [PASS] router stays within its 1320-word session budget ($words)"
else
  echo "  [FAIL] router stays within its 1320-word session budget ($words)"
  FAILURES=$((FAILURES + 1))
fi

forbidden='grok|gpt-|-xhigh|[Cc]ursor|setup-pstack|deslop|control-ui|control-cli|AskQuestion|generalPurpose|watch-pr|origin pr|Graphite|/loop|poteto'

while IFS= read -r name; do
  [[ -n "$name" ]] || continue
  f="$PLAYBOOKS/$name.md"
  if [[ ! -f "$f" ]]; then
    echo "  [FAIL] playbooks/$name.md exists"
    FAILURES=$((FAILURES + 1))
    continue
  fi
  echo "  [PASS] playbooks/$name.md exists"
  if head -1 "$f" | grep -qE '^### '; then
    echo "  [PASS] playbooks/$name.md starts with a ### title"
  else
    echo "  [FAIL] playbooks/$name.md starts with a ### title"
    FAILURES=$((FAILURES + 1))
  fi
  check "playbooks/$name.md has a Reply contract" "$f" "**Reply:**"
  if grep -qE '^_Adapted from |^_Original to Text2Prod\._$' "$f"; then
    echo "  [FAIL] playbooks/$name.md has no per-file credit line (credits live in LICENSE)"
    FAILURES=$((FAILURES + 1))
  else
    echo "  [PASS] playbooks/$name.md has no per-file credit line (credits live in LICENSE)"
  fi

  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ -n "$line" ]] || continue
    printf '%s' "$line" | grep -q 'skip:' && continue
    for skill in $(printf '%s' "$line" | grep -oE '[Tt]he `[a-z-]+` skill' | sed -E 's/[Tt]he `([a-z-]+)` skill/\1/'); do
      if [[ -d "$REPO_ROOT/skills/$skill" ]]; then
        echo "  [PASS] playbooks/$name.md: skill $skill exists"
      else
        echo "  [FAIL] playbooks/$name.md: skill $skill exists"
        FAILURES=$((FAILURES + 1))
      fi
    done
  done <"$f"

  for ref in $(grep -oE 'playbooks/[a-z-]+\.md' "$f" | sort -u); do
    if [[ -f "$REPO_ROOT/skills/zed-mode/$ref" ]]; then
      echo "  [PASS] playbooks/$name.md: $ref exists"
    else
      echo "  [FAIL] playbooks/$name.md: $ref exists"
      FAILURES=$((FAILURES + 1))
    fi
  done

  for ref in $(grep -oE 'principles/references/[a-z-]+\.md' "$f" | sort -u); do
    if [[ -f "$REPO_ROOT/skills/$ref" ]]; then
      echo "  [PASS] playbooks/$name.md: $ref exists"
    else
      echo "  [FAIL] playbooks/$name.md: $ref exists"
      FAILURES=$((FAILURES + 1))
    fi
  done

  if hits="$(grep -nE 'force-push' "$f" | grep -viE 'pause|\bgo\b|grant|asked|never|no base|forbidden|zero-writes|stops on')" && [[ -n "$hits" ]]; then
    echo "  [FAIL] playbooks/$name.md gates every force-push"
    printf '%s\n' "$hits" | sed 's/^/    /'
    FAILURES=$((FAILURES + 1))
  else
    echo "  [PASS] playbooks/$name.md gates every force-push"
  fi

  if hits="$(grep -nE '^skip:' "$f")" && [[ -n "$hits" ]]; then
    echo "  [FAIL] playbooks/$name.md ships no unported-step stub"
    printf '%s\n' "$hits" | sed 's/^/    /'
    FAILURES=$((FAILURES + 1))
  else
    echo "  [PASS] playbooks/$name.md ships no unported-step stub"
  fi

  if hits="$(grep -nE "$forbidden" "$f")" && [[ -n "$hits" ]]; then
    echo "  [FAIL] playbooks/$name.md has no forbidden tokens"
    printf '%s\n' "$hits" | sed 's/^/    /'
    FAILURES=$((FAILURES + 1))
  else
    echo "  [PASS] playbooks/$name.md has no forbidden tokens"
  fi
done <<<"$names"

for f in "$PLAYBOOKS"/*.md; do
  [[ -f "$f" ]] || continue
  stem="$(basename "$f" .md)"
  if printf '%s\n' "$names" | grep -qx "$stem"; then
    echo "  [PASS] playbooks/$stem.md is in the table"
  else
    echo "  [FAIL] playbooks/$stem.md is in the table"
    FAILURES=$((FAILURES + 1))
  fi
done

finish "playbooks test"
