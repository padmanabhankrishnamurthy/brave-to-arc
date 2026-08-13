# Installation details

## Files installed

The installer copies the Spoon to:

```text
~/.hammerspoon/Spoons/BraveToArc.spoon/init.lua
```

It adds this marked block to `~/.hammerspoon/init.lua`:

```lua
-- BEGIN BraveToArc managed configuration
hs.loadSpoon("BraveToArc")
spoon.BraveToArc:start()
-- END BraveToArc managed configuration
```

Existing configuration remains in place. Before updating an existing file or
Spoon, the installer creates a timestamped copy in:

```text
~/.hammerspoon/.brave-to-arc-backups/
```

Running the installer again updates the Spoon and does not duplicate the
loader block.

## System configuration

The runtime needs two macOS capabilities:

- **Accessibility** lets Hammerspoon press Brave's visible vertical-tabs
  control and register the shortcuts.
- **Automation for Brave Browser** lets Hammerspoon request the active tab URL
  only when `Command-Shift-C` is pressed.

No Input Monitoring or Driver Extension is required.

`Command-Z` needs no additional permission. Hammerspoon translates it to
Brave's native `Command-Shift-T` only while Brave is frontmost.

The macOS Brave App Shortcut must map the exact menu title `Save Page As...` to
`Command-Option-S`. This frees `Command-S` for the vertical-tabs action while
preserving Save Page.

Brave must have vertical tabs and **Auto expand vertical tabs independently per
window** enabled. The adapter then remembers the desired state of each Brave
window and corrects brief state synchronization when focus moves between
windows.

## Reversal boundaries

The uninstall script removes only the managed Hammerspoon block and moves the
Spoon into the backup directory. It deliberately does not:

- Delete Hammerspoon.
- Remove Hammerspoon permissions that another configuration may need.
- Change Brave or macOS settings automatically.
- Delete recoverable backups.

Remove the Brave App Shortcut through System Settings and restart Brave to
restore the normal `Command-S` Save Page behavior.
