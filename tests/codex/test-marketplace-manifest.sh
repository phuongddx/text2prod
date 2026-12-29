#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
MARKETPLACE="$REPO_ROOT/.claude-plugin/marketplace.json"

python3 - "$MARKETPLACE" "$REPO_ROOT" <<'PY'
import json
import sys
from pathlib import Path

marketplace_path = Path(sys.argv[1])
repo_root = Path(sys.argv[2])

if not marketplace_path.exists():
    raise AssertionError(".claude-plugin/marketplace.json must exist")

marketplace = json.loads(marketplace_path.read_text(encoding="utf-8"))

def assert_equal(actual, expected, label):
    if actual != expected:
        raise AssertionError(f"{label}: expected {expected!r}, got {actual!r}")

assert_equal(marketplace.get("name"), "text2prod", "marketplace name")

plugins = marketplace.get("plugins")
if not isinstance(plugins, list):
    raise AssertionError("plugins must be a list")

matching_plugins = [plugin for plugin in plugins if plugin.get("name") == "text2prod"]
assert_equal(len(matching_plugins), 1, "text2prod plugin entry count")

plugin = matching_plugins[0]
assert_equal(plugin.get("source"), "./", "plugin source")

# Expected version comes from package.json — the same source of truth
# bump-version.sh keeps in sync — so a version bump never breaks this test.
package = json.loads((repo_root / "package.json").read_text(encoding="utf-8"))
assert_equal(plugin.get("version"), package.get("version"), "marketplace plugin version")

plugin_manifest = repo_root / ".codex-plugin" / "plugin.json"
if not plugin_manifest.exists():
    raise AssertionError(".codex-plugin/plugin.json must exist")

manifest = json.loads(plugin_manifest.read_text(encoding="utf-8"))
assert_equal(manifest.get("name"), plugin.get("name"), "plugin manifest name")
assert_equal(manifest.get("version"), plugin.get("version"), "plugin manifest version")

assert_equal(manifest.get("hooks"), "./.codex-plugin/hooks.json", "explicit Codex hooks")
config = json.loads((repo_root / manifest["hooks"]).read_text(encoding="utf-8"))
[start] = config["hooks"]["SessionStart"]
assert_equal(set(start["matcher"].split("|")), {"startup", "resume", "clear", "compact", "fork"}, "session events")
[handler] = start["hooks"]
assert_equal(handler["type"], "command", "hook type")
assert_equal(handler["command"], 'bash "${PLUGIN_ROOT}/hooks/session-start" codex', "Codex bootstrap")

print("Codex marketplace manifest looks good")
PY
