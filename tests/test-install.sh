#!/bin/sh
set -eu

REPO_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TEST_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/brave-to-arc-test.XXXXXX")

cleanup() {
  case "$TEST_ROOT" in
    "${TMPDIR:-/tmp}"/brave-to-arc-test.*) rm -rf "$TEST_ROOT" ;;
    *) echo "Refusing to remove unexpected test path: $TEST_ROOT" >&2 ;;
  esac
}
trap cleanup EXIT INT TERM

mkdir -p "$TEST_ROOT/.hammerspoon"
printf '%s\n' '-- existing user configuration' > "$TEST_ROOT/.hammerspoon/init.lua"

BRAVE_TO_ARC_HOME="$TEST_ROOT" "$REPO_ROOT/scripts/install.sh"
BRAVE_TO_ARC_HOME="$TEST_ROOT" "$REPO_ROOT/scripts/install.sh"

SPOON_FILE="$TEST_ROOT/.hammerspoon/Spoons/BraveToArc.spoon/init.lua"
INIT_FILE="$TEST_ROOT/.hammerspoon/init.lua"

test -f "$SPOON_FILE"
cmp "$REPO_ROOT/Spoons/BraveToArc.spoon/init.lua" "$SPOON_FILE"
grep -Fq -- 'obj.version = "0.2.0"' "$SPOON_FILE"
grep -Fq -- 'reopenRecentlyClosedTab = { { "cmd" }, "z" }' "$SPOON_FILE"
grep -Fq -- 'hs.eventtap.keyStroke({ "cmd", "shift" }, "t", 0)' "$SPOON_FILE"
grep -Fq -- '-- existing user configuration' "$INIT_FILE"
test "$(grep -Fc -- '-- BEGIN BraveToArc managed configuration' "$INIT_FILE")" -eq 1
test "$(grep -Fc -- 'hs.loadSpoon("BraveToArc")' "$INIT_FILE")" -eq 1

BRAVE_TO_ARC_HOME="$TEST_ROOT" "$REPO_ROOT/scripts/uninstall.sh"

test ! -d "$TEST_ROOT/.hammerspoon/Spoons/BraveToArc.spoon"
grep -Fq -- '-- existing user configuration' "$INIT_FILE"
test "$(grep -Fc -- '-- BEGIN BraveToArc managed configuration' "$INIT_FILE")" -eq 0
test -n "$(find "$TEST_ROOT/.hammerspoon/.brave-to-arc-backups" -mindepth 1 -maxdepth 1 -print -quit)"

echo "Installer idempotency and reversible uninstall checks passed."
