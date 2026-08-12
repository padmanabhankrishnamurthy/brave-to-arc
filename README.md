# Brave to Arc

Brave to Arc ports selected Arc browser behaviors to Brave using the smallest
stable integration available for each feature.

The project is intentionally hybrid:

- Use Brave's native settings when Brave already implements the behavior.
- Use a Chrome extension when a public extension API can implement the feature
  reliably.
- Use a small macOS adapter when browser shortcuts or native UI are otherwise
  inaccessible.
- Consider Brave source changes only for features that cannot be delivered at a
  higher level.

This avoids extension code that cannot control the relevant browser UI.
Chromium reserves some browser shortcuts, and third-party extensions do not
have a public API for Brave's vertical-tab strip.

## Current feature

The first feature maps `Command-S` to Brave's visible **Minimize Tabs** and
**Expand Tabs** control. It toggles vertical tabs in the focused Brave window
from normal webpages and Brave internal pages.

Brave's original Save Page action has moved to `Command-Option-S`. Shortcuts in
other applications continue to receive `Command-S` normally.

The implementation uses Hammerspoon as a small macOS adapter. It captures
`Command-S`, checks whether Brave is frontmost, and presses the focused Brave
window's vertical-tabs accessibility button. Brave can briefly synchronize its
manual expanded state across windows, so the adapter remembers the desired
state of each Brave window and restores it when that window receives focus.

See [the shortcut registry](docs/shortcuts.md) for status and implementation
details.

## macOS setup

This setup was verified with Brave 1.93.134 and Hammerspoon 1.1.1 on macOS.

1. Install [Hammerspoon](https://www.hammerspoon.org/) from its official
   release.
2. Copy [`hammerspoon/init.lua`](hammerspoon/init.lua) to
   `~/.hammerspoon/init.lua`. If a Hammerspoon configuration already exists,
   merge this file into it instead of replacing it.
3. Open Hammerspoon, grant it Accessibility permission, and enable
   **Launch Hammerspoon at login**.
4. In **System Settings > Keyboard > Keyboard Shortcuts > App Shortcuts**, add
   an entry for **Brave Browser** with the exact menu title `Save Page As...`
   and assign `Command-Option-S`.
5. Quit and reopen Brave so it reloads the macOS menu shortcut.
6. Open `brave://settings/appearance`, enable vertical tabs, and enable
   **Auto expand vertical tabs independently per window**.
7. Leave Brave's **Collapse Tabs** command at its default `Command-Shift-L`
   binding. Do not add `Command-S` there.

## Reversal

1. Remove the Brave-to-Arc code from `~/.hammerspoon/init.lua`, then reload or
   quit Hammerspoon.
2. In macOS App Shortcuts, remove the Brave Browser entry for
   `Save Page As...`.
3. Quit and reopen Brave to restore its default `Command-S` Save Page shortcut.
4. Disable Hammerspoon's launch-at-login and Accessibility access if no other
   Hammerspoon configuration needs them.
5. Disable **Auto expand vertical tabs independently per window** if global
   vertical-tab state is preferred.

## Adding features

Record each behavior in the shortcut registry before selecting an
implementation backend. Add an extension module only when the required public
browser APIs exist and work across every browser context in scope.
