# Shortcut registry

This registry is the source of truth for Arc-style keyboard behaviors and the
backend selected for each one.

| ID | Arc shortcut | Behavior | Backend | Brave target | Displaced shortcut | Scope | Status |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `toggle-vertical-tabs` | `Command-S` | Toggle the vertical-tab strip | Hammerspoon plus macOS App Shortcuts | Focused window's `Minimize Tabs`, `Expand Tabs`, or `Show Tabs` accessibility button | `Save Page As...` moved to `Command-Option-S` | Focused Brave window | Active and verified |
| `copy-current-url` | `Command-Shift-C` | Copy the complete active-tab URL | Hammerspoon plus Brave AppleScript | URL of the active tab in Brave's front window | None | Focused Brave window | Active and verified |
| `reopen-recently-closed-tab` | `Command-Z` | Reopen closed tabs from newest to oldest | Hammerspoon plus Brave's native shortcut | `Command-Shift-T` / **Reopen Closed Tab** | Undo inside Brave | Frontmost Brave application | Active and verified |

## Backend notes

### `toggle-vertical-tabs`

Brave 1.93.136 exposes a **Collapse Tabs** command in its shortcut registry,
but neither its default `Command-Shift-L` binding nor an added `Command-S`
binding dispatches to Brave's vertical-tab strip. The custom `Command-S`
binding was removed after this regression was confirmed.

A Chrome extension is unsuitable because Chromium gives built-in browser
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

### `copy-current-url`

`Command-Shift-C` is registered by the Hammerspoon Spoon:

- When Brave is frontmost, Hammerspoon uses Brave's macOS AppleScript interface
  to request the URL of the active tab in the front window.
- Brave reports its internal `brave://` pages as `chrome://` through
  AppleScript, so the Spoon normalizes that one leading scheme to match the URL
  shown in Brave.
- It writes the returned string to the macOS clipboard and shows a short
  **URL copied** alert.
- When another application is frontmost, it forwards the original
  `Command-Shift-C` event unchanged.
- If Brave returns no URL or clipboard writing fails, it leaves the clipboard
  untouched, logs the error, and shows a failure alert.

This route works on browser-owned pages without page-content access. It needs
macOS Automation permission for Hammerspoon to control Brave, but introduces no
Chrome extension permissions.

### `reopen-recently-closed-tab`

`Command-Z` is registered by the Hammerspoon Spoon:

- When Brave is frontmost, Hammerspoon emits Brave's native `Command-Shift-T`
  shortcut.
- Brave owns the recently closed stack. Each invocation removes and restores
  its newest entry, so repeated presses naturally continue to the next older
  tab.
- When another application is frontmost, Hammerspoon forwards the original
  `Command-Z` event unchanged, preserving normal Undo.
- Inside Brave, the shortcut intentionally replaces Undo, including while a
  webpage text field or the address bar is focused. **Edit > Undo** remains
  available from Brave's menu.

This route does not inspect browsing history or store URLs in Hammerspoon.

## Runtime permissions

Hammerspoon needs Accessibility permission, launch at login, and Automation
permission for Brave URL access. It does not need Input Monitoring, a Driver
Extension, shell commands during normal use, or direct edits to Brave
preference files.

## Verification record

Verified for `toggle-vertical-tabs` on Brave 1.93.136 and Hammerspoon 1.1.1:

- `Command-S` toggles vertical tabs on `example.com` without opening Save Page.
- `Command-S` toggles vertical tabs on `brave://settings` pages.
- Pressing `Command-S` twice returns the focused window to its original state.
- Two Brave windows retain independent expanded or collapsed states as focus
  moves between them.
- `Command-Option-S` opens Brave's Save Page dialog.
- `Command-S` continues to invoke Save outside Brave.
- Brave retains `Command-Shift-L` as the default **Collapse Tabs** binding.

Verified for `copy-current-url` on the same environment:

- `Command-Shift-C` copied a complete HTTPS URL containing a multi-segment
  path from the active Brave tab.
- The shortcut copied `brave://settings/appearance` from a Brave internal page.
- Brave's underlying `chrome://` AppleScript URL was normalized to the visible
  `brave://` form.
- The clipboard was updated and the **URL copied** success alert appeared.
- The shortcut remained active after Hammerspoon reload and Brave restart.
- `Command-Shift-C` retained its normal Finder behavior outside Brave.

Verified for `reopen-recently-closed-tab` on the same environment:

- Three disposable tabs were closed in the order C, B, A.
- Three successive `Command-Z` presses reopened A, B, C, confirming newest to
  oldest ordering.
- A normal TextEdit `Command-Z` still performed Undo outside Brave.
- The shortcut remained active after Hammerspoon reload and Brave restart.

The Spoon packaging was also verified without regressing the first shortcut:

- The installer completed twice without duplicating its loader block.
- The isolated uninstall test preserved pre-existing Hammerspoon content and
  kept recoverable backups.
- `Command-S` still toggled the sidebar on a Brave internal page after restart.
- A normal TextEdit `Command-S` still opened TextEdit's Save dialog.
- With two Brave windows, one remained expanded while the other remained
  collapsed after switching focus.
