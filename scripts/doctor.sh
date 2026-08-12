#!/bin/sh
set -u

REPO_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TARGET_HOME=${BRAVE_TO_ARC_HOME:-$HOME}
HAMMERSPOON_DIR="$TARGET_HOME/.hammerspoon"
SPOON_FILE="$HAMMERSPOON_DIR/Spoons/BraveToArc.spoon/init.lua"
SOURCE_SPOON="$REPO_ROOT/Spoons/BraveToArc.spoon/init.lua"
INIT_FILE="$HAMMERSPOON_DIR/init.lua"
FAILURES=0

pass() {
  printf 'PASS  %s\n' "$1"
}

warn() {
  printf 'WARN  %s\n' "$1"
}

fail() {
  printf 'FAIL  %s\n' "$1"
  FAILURES=$((FAILURES + 1))
}

if [ "$(uname -s)" = "Darwin" ]; then
  pass "Running on macOS"
else
  fail "BraveToArc requires macOS"
fi

if [ -d "/Applications/Brave Browser.app" ]; then
  pass "Brave Browser is installed"
else
  fail "Brave Browser was not found in /Applications"
fi

if [ -d "/Applications/Hammerspoon.app" ]; then
  pass "Hammerspoon is installed"
else
  fail "Hammerspoon was not found in /Applications"
fi

if [ -f "$SPOON_FILE" ]; then
  pass "BraveToArc Spoon is installed"
  if cmp -s "$SOURCE_SPOON" "$SPOON_FILE"; then
    pass "Installed Spoon matches this checkout"
  else
    fail "Installed Spoon differs from this checkout; run scripts/install.sh"
  fi
else
  fail "BraveToArc Spoon is not installed"
fi

if [ -f "$INIT_FILE" ] && grep -Fq -- "-- BEGIN BraveToArc managed configuration" "$INIT_FILE"; then
  pass "Hammerspoon loader is configured"
else
  fail "Hammerspoon loader is missing"
fi

if pgrep -x Hammerspoon >/dev/null 2>&1; then
  pass "Hammerspoon is running"
else
  warn "Hammerspoon is not running"
fi

SAVE_MAPPING=$(defaults read com.brave.Browser NSUserKeyEquivalents 2>/dev/null || true)
if printf '%s' "$SAVE_MAPPING" | grep -Fq '"Save Page As..." = "@~s"'; then
  pass "Brave Save Page is mapped to Command-Option-S"
else
  warn "Could not confirm the Brave Save Page mapping"
fi

PREFERENCES="$TARGET_HOME/Library/Application Support/BraveSoftware/Brave-Browser/Default/Preferences"
if [ -f "$PREFERENCES" ]; then
  PER_WINDOW=$(/usr/bin/plutil -extract brave.tabs.vertical_tabs_expanded_state_per_window raw "$PREFERENCES" 2>/dev/null || true)
  if [ "$PER_WINDOW" = "true" ]; then
    pass "Per-window vertical-tab state is enabled"
  else
    warn "Per-window vertical-tab state is not enabled or could not be read"
  fi
else
  warn "Brave Default profile preferences were not found"
fi

if [ "$FAILURES" -gt 0 ]; then
  printf '\n%d required check(s) failed.\n' "$FAILURES"
  exit 1
fi

printf '\nRequired file and application checks passed. Complete the UI behavior tests in AGENTS.md.\n'
