#!/bin/sh
set -eu

REPO_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TARGET_HOME=${BRAVE_TO_ARC_HOME:-$HOME}
HAMMERSPOON_DIR="$TARGET_HOME/.hammerspoon"
SPOONS_DIR="$HAMMERSPOON_DIR/Spoons"
SOURCE_SPOON="$REPO_ROOT/Spoons/BraveToArc.spoon"
TARGET_SPOON="$SPOONS_DIR/BraveToArc.spoon"
INIT_FILE="$HAMMERSPOON_DIR/init.lua"
BACKUP_DIR="$HAMMERSPOON_DIR/.brave-to-arc-backups"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
BEGIN_MARKER="-- BEGIN BraveToArc managed configuration"
END_MARKER="-- END BraveToArc managed configuration"

if [ "$(uname -s)" != "Darwin" ]; then
  echo "BraveToArc requires macOS." >&2
  exit 1
fi

if [ ! -f "$SOURCE_SPOON/init.lua" ]; then
  echo "BraveToArc Spoon source is missing: $SOURCE_SPOON/init.lua" >&2
  exit 1
fi

mkdir -p "$SPOONS_DIR" "$BACKUP_DIR"

if [ -e "$TARGET_SPOON" ]; then
  cp -R "$TARGET_SPOON" "$BACKUP_DIR/BraveToArc.spoon.$TIMESTAMP"
fi
mkdir -p "$TARGET_SPOON"
cp "$SOURCE_SPOON/init.lua" "$TARGET_SPOON/init.lua"

if [ -f "$INIT_FILE" ]; then
  cp -p "$INIT_FILE" "$BACKUP_DIR/init.lua.$TIMESTAMP"
else
  : > "$INIT_FILE"
fi

if ! grep -Fq -- "$BEGIN_MARKER" "$INIT_FILE"; then
  if [ -s "$INIT_FILE" ]; then
    printf '\n' >> "$INIT_FILE"
  fi
  {
    printf '%s\n' "$BEGIN_MARKER"
    printf '%s\n' 'hs.loadSpoon("BraveToArc")'
    printf '%s\n' 'spoon.BraveToArc:start()'
    printf '%s\n' "$END_MARKER"
  } >> "$INIT_FILE"
fi

echo "Installed BraveToArc Spoon at $TARGET_SPOON"
echo "Hammerspoon loader is present in $INIT_FILE"
echo "Backup directory: $BACKUP_DIR"
