# Shortcut registry

This registry is the source of truth for Arc-style keyboard behaviors and the
backend selected for each one.

| ID | Arc shortcut | Behavior | Backend | Brave target | Displaced shortcut | Scope | Status |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `toggle-vertical-tabs` | `Command-S` | Toggle the vertical-tab strip | Hammerspoon plus macOS App Shortcuts | Focused window's `Minimize Tabs` or `Expand Tabs` accessibility button | `Save Page As...` moved to `Command-Option-S` | Focused Brave window | Active and verified |

## Backend notes

### `toggle-vertical-tabs`

Brave 1.93.134 exposes a **Collapse Tabs** command in its shortcut registry,
but neither its default `Command-Shift-L` binding nor an added `Command-S`
binding dispatches to Brave's vertical-tab strip. The custom `Command-S`
binding was removed after this regression was confirmed.

A Chrome extension is also unsuitable because Chromium gives built-in browser
shortcuts priority and exposes no public extension API for toggling Brave's
vertical-tab strip.

The macOS App Shortcut frees `Command-S` by moving Save Page to
`Command-Option-S`. Hammerspoon then captures `Command-S`:

- When Brave is frontmost, it finds the focused Brave window's vertical-tabs
  accessibility button and performs its `AXPress` action.
- When another application is frontmost, it forwards the original
  `Command-S` event to that application.
- It remembers expanded or collapsed state by Brave window and restores that
  state after focus changes. This compensates for Brave briefly synchronizing
  the manual vertical-tab state across windows.

Hammerspoon needs Accessibility permission and is configured to launch at
login. It does not need Input Monitoring, a Driver Extension, shell commands,
or direct edits to Brave preference files.

## Verification record

Verified on Brave 1.93.134 and Hammerspoon 1.1.1:

- `Command-S` toggles vertical tabs on `example.com` without opening Save Page.
- `Command-S` toggles vertical tabs on `brave://settings` pages.
- Pressing `Command-S` twice returns the focused window to its original state.
- Two Brave windows retain independent expanded or collapsed states as focus
  moves between them.
- `Command-Option-S` opens Brave's Save Page dialog.
- `Command-S` continues to invoke Save outside Brave.
- Brave retains `Command-Shift-L` as the default **Collapse Tabs** binding.
