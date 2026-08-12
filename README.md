# Brave to Arc

[![Tests](https://github.com/padmanabhankrishnamurthy/brave-to-arc/actions/workflows/test.yml/badge.svg)](https://github.com/padmanabhankrishnamurthy/brave-to-arc/actions/workflows/test.yml)

Brave to Arc ports selected Arc browser behaviors to Brave using the smallest
stable integration available for each feature.

## Features

| Shortcut | Behavior in Brave | Behavior elsewhere |
| --- | --- | --- |
| `Command-S` | Toggle the focused window between normal and immersive view | Pass through unchanged |
| `Command-Shift-C` | Copy the active tab URL | Pass through unchanged |

Brave's original **Save Page As...** action moves to `Command-Option-S`.

## Install with Codex

Give Codex this prompt:

> Clone https://github.com/padmanabhankrishnamurthy/brave-to-arc, read its
> AGENTS.md, install Brave to Arc on this Mac, and verify both shortcuts.

Codex will perform the installation and configuration. You only need to
approve macOS security dialogs when requested. The repository-level
[`AGENTS.md`](AGENTS.md) is the installation contract and includes setup,
verification, rollback, and safety requirements.

## Requirements

- macOS
- Brave Browser with vertical tabs enabled
- [Hammerspoon](https://www.hammerspoon.org/) with Accessibility permission

This release was verified with Brave 1.93.136 and Hammerspoon 1.1.1.

## How it works

The project is intentionally hybrid:

- Brave's own settings provide vertical tabs and per-window expansion.
- A macOS App Shortcut moves Save Page from `Command-S` to `Command-Option-S`.
- The `BraveToArc` Hammerspoon Spoon handles shortcuts that browser extensions
  cannot reliably control.
- `Command-S` collapses vertical tabs and enters native macOS full screen with
  Brave's toolbar hidden. Pressing it again exits full screen and expands the
  tabs.
- The Spoon uses Brave's **Always Show Toolbar in Full Screen** menu setting and
  its visible **Minimize Tabs**, **Expand Tabs**, or **Show Tabs** accessibility
  button. This is the closest supported equivalent to Arc's frameless view;
  Brave does not expose a windowed **Hide Toolbar** command.
- `Command-Shift-C` asks Brave for the active tab URL through its macOS
  AppleScript interface and places that URL on the clipboard.

The Spoon does not inspect page contents, send data over the network, require a
Chrome extension, use Karabiner, or edit Brave preference files.

See the [shortcut registry](docs/shortcuts.md) for detailed routing decisions.

## Manual installation

The Codex installation is recommended. For manual setup:

1. Install Hammerspoon from its official release and grant it Accessibility
   permission.
2. Enable **Launch Hammerspoon at login**.
3. Run `scripts/install.sh` from this checkout, then reload Hammerspoon.
4. In **System Settings > Keyboard > Keyboard Shortcuts > App Shortcuts**, add
   an entry for **Brave Browser** with the exact menu title `Save Page As...`
   and assign `Command-Option-S`.
5. Quit and reopen Brave.
6. Open `brave://settings/appearance`, enable vertical tabs, and enable
   **Auto expand vertical tabs independently per window**.
7. In Brave's **View** menu, leave **Always Show Toolbar in Full Screen**
   unchecked. The Spoon also enforces this when entering immersive view.
8. The first URL-copy attempt may ask whether Hammerspoon can control Brave.
   Approve that macOS Automation request.
9. Run `scripts/doctor.sh`, then complete the behavior checks in
   [`AGENTS.md`](AGENTS.md).

The installer preserves an existing Hammerspoon configuration, adds one marked
loader block, and stores recoverable backups under
`~/.hammerspoon/.brave-to-arc-backups/`.

## Configuration

The default loader is:

```lua
hs.loadSpoon("BraveToArc")
spoon.BraveToArc:start()
```

To change or disable a shortcut, configure it before `start()`:

```lua
hs.loadSpoon("BraveToArc")
spoon.BraveToArc:bindHotkeys({
  toggleVerticalTabs = { { "cmd" }, "s" },
  copyCurrentURL = { { "cmd", "shift" }, "c" },
})
spoon.BraveToArc:start()
```

Use `false` as a mapping value to disable that shortcut. Set
`spoon.BraveToArc.showCopyAlert = false` to hide the short **URL copied** alert.
Set `spoon.BraveToArc.hideTopBarWithVerticalTabs = false` before `start()` to
restore the original sidebar-only `Command-S` behavior.

## Uninstall

Run `scripts/uninstall.sh`, then reload Hammerspoon. The script removes only the
managed loader and moves the Spoon into the recoverable backup directory.

To finish reversal, remove the Brave **Save Page As...** App Shortcut through
System Settings and restart Brave. Re-enable **Always Show Toolbar in Full
Screen** in Brave's **View** menu if that was your earlier preference. Disable
Hammerspoon permissions or remove Hammerspoon only if nothing else uses it.

## Development

Run the non-destructive installer tests with:

```sh
./tests/test-install.sh
```

Changes to a shortcut must update [`docs/shortcuts.md`](docs/shortcuts.md) and
include end-to-end verification on a webpage, a Brave internal page, and a
non-Brave application.

## License

[MIT](LICENSE)
