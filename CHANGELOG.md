# Changelog

## 0.2.0 - 2026-08-13

- Map `Command-Z` to Brave's native **Reopen Closed Tab** action.
- Reopen successively older tabs on repeated presses using Brave's own closed
  tab stack.
- Preserve normal `Command-Z` Undo behavior outside Brave.

## 0.1.0 - 2026-08-12

- Map `Command-S` to Brave's focused-window vertical-tabs toggle.
- Map `Command-Shift-C` to copy the active Brave tab URL.
- Preserve both shortcuts' normal behavior outside Brave.
- Package the integration as a reusable Hammerspoon Spoon.
- Add idempotent installation, diagnostics, and reversible removal tooling.
