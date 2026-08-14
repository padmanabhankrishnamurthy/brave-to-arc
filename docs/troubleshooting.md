# Troubleshooting

## `Command-S` still opens Save Page

- Confirm the Brave App Shortcut uses the exact title `Save Page As...`.
- Confirm it is assigned to `Command-Option-S`.
- Quit and reopen Brave after changing the App Shortcut.
- Confirm the Spoon loaded without errors in the Hammerspoon Console.

## `Command-S` does nothing

- Enable vertical tabs in `brave://settings/appearance`.
- Confirm Hammerspoon has Accessibility permission.
- Confirm the focused application is Brave Browser.
- Inspect the Hammerspoon Console for an error about the vertical-tabs button.
  Brave may have changed the accessibility label or hierarchy.

## URL copying fails

- Trigger `Command-Shift-C` while Brave is frontmost and has an open window.
- In **System Settings > Privacy & Security > Automation**, confirm Hammerspoon
  is allowed to control Brave Browser.
- Inspect the Hammerspoon Console for the AppleScript error returned by Brave.
- Internal pages are copied with their user-visible `brave://` scheme even
  though Brave's AppleScript interface reports them as `chrome://` URLs.

## `Command-Z` does not reopen a tab

- Confirm Brave is frontmost and has a recently closed tab or window.
- Confirm the Spoon loaded the `Command-Z` hotkey without errors in the
  Hammerspoon Console.
- Test Brave's native `Command-Shift-T`. `Command-Z` deliberately routes to
  that command and uses the same recently closed stack.

## Undo is needed inside Brave

`Command-Z` intentionally reopens a tab whenever Brave is frontmost, even while
the address bar or a webpage text field has focus. Use **Edit > Undo**, or
disable or remap `reopenRecentlyClosedTab` in the Spoon configuration.

## A shortcut is affected outside Brave

The Spoon temporarily disables its matching global hotkey, emits the original
keystroke, and re-enables interception after 50 milliseconds. If an application
still behaves differently, record the application, shortcut, and expected
behavior in a GitHub issue.

## Window state changes after switching windows

Enable **Auto expand vertical tabs independently per window**. The Spoon checks
the focused Brave window every 100 milliseconds and restores its remembered
state briefly after focus changes.

## Diagnostics

Run `scripts/doctor.sh` from the repository. It reports application, installed
file, loader, App Shortcut, and Brave setting status. It does not replace the
behavior tests in `AGENTS.md`.
