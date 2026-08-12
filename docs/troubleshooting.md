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

## The top toolbar remains visible

- In Brave's **View** menu, confirm **Always Show Toolbar in Full Screen** is
  unchecked.
- Confirm Brave actually entered native macOS full screen. Brave does not offer
  a supported way to hide its toolbar in an ordinary window.
- Move the pointer away from the top edge. macOS temporarily reveals browser
  chrome when the pointer reaches that edge.

## The sidebar expands slowly when leaving immersive view

macOS animates the full-screen transition before Brave exposes its toolbar
controls again. The Spoon retries for up to five seconds and expands the tabs as
soon as the accessibility button returns.

## URL copying fails

- Trigger `Command-Shift-C` while Brave is frontmost and has an open window.
- In **System Settings > Privacy & Security > Automation**, confirm Hammerspoon
  is allowed to control Brave Browser.
- Inspect the Hammerspoon Console for the AppleScript error returned by Brave.
- Internal pages are copied with their user-visible `brave://` scheme even
  though Brave's AppleScript interface reports them as `chrome://` URLs.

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
