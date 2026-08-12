#!/bin/sh
set -eu

TARGET_HOME=${BRAVE_TO_ARC_HOME:-$HOME}
HAMMERSPOON_DIR="$TARGET_HOME/.hammerspoon"
TARGET_SPOON="$HAMMERSPOON_DIR/Spoons/BraveToArc.spoon"
INIT_FILE="$HAMMERSPOON_DIR/init.lua"
BACKUP_DIR="$HAMMERSPOON_DIR/.brave-to-arc-backups"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
BEGIN_MARKER="-- BEGIN BraveToArc managed configuration"
END_MARKER="-- END BraveToArc managed configuration"

mkdir -p "$BACKUP_DIR"

if [ -f "$INIT_FILE" ] && grep -Fq -- "$BEGIN_MARKER" "$INIT_FILE"; then
  cp -p "$INIT_FILE" "$BACKUP_DIR/init.lua.before-uninstall.$TIMESTAMP"
  TEMP_FILE=$(mktemp "$HAMMERSPOON_DIR/init.lua.brave-to-arc.XXXXXX")
  awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" '
    $0 == begin { skipping = 1; next }
    $0 == end { skipping = 0; next }
    !skipping { print }
  ' "$INIT_FILE" > "$TEMP_FILE"
  mv "$TEMP_FILE" "$INIT_FILE"
fi

if [ -d "$TARGET_SPOON" ]; then
  mv "$TARGET_SPOON" "$BACKUP_DIR/BraveToArc.spoon.removed.$TIMESTAMP"
fi

echo "Removed BraveToArc from Hammerspoon. Recoverable backups are in $BACKUP_DIR"
echo "Remove the Brave Save Page App Shortcut through System Settings to restore Command-S."
