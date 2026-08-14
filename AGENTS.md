# Brave to Arc agent instructions

## Purpose

This repository is designed so a user can ask Codex to install Brave to Arc on
their Mac. Installation means configuring the machine and verifying the actual
shortcuts, not merely copying files.

## Safety requirements

- Run commands and operate supported macOS interfaces directly. Do not ask the
  user to run terminal commands.
- Never request, record, echo, or store a password in this repository.
- Trigger macOS permission or authentication dialogs normally and ask only for
  approval or password entry when the environment requires it.
- Install Hammerspoon only from its official website, official GitHub release,
  or the Homebrew cask.
- Preserve existing Hammerspoon configuration. Never replace an unrelated
  `~/.hammerspoon/init.lua`.
- Apply Brave and macOS settings through their supported user interfaces. Do
  not write directly to Brave preference files.
- Create recoverable backups before changing an existing local configuration.
- Do not install Karabiner or a Chrome extension for the current features.

## Installation workflow

When the user asks to install the project:

1. Confirm the host is macOS and `/Applications/Brave Browser.app` exists.
2. Read `README.md`, `docs/installation.md`, and `docs/shortcuts.md`.
3. Inspect `~/.hammerspoon/init.lua` if it exists. Preserve all unrelated code.
4. If Hammerspoon is absent, install its current stable release from an
   approved official source and launch it.
5. Run `scripts/install.sh`. It is idempotent and installs the Spoon plus a
   marked loader block.
6. Reload Hammerspoon. Grant Accessibility permission and enable launch at
   login when they are not already enabled.
7. In macOS App Shortcuts for Brave Browser, assign the exact menu command
   `Save Page As...` to `Command-Option-S`. Do not modify the preference file
   directly. Restart Brave afterward.
8. In `brave://settings/appearance`, enable vertical tabs and **Auto expand
   vertical tabs independently per window**.
9. Leave Brave's native **Collapse Tabs** command at its default
   `Command-Shift-L`. Do not assign `Command-S` in Brave's shortcut settings.
10. Trigger `Command-Shift-C` once in Brave. If macOS asks whether Hammerspoon
    may control Brave Browser, approve the Automation permission.
11. Run `scripts/doctor.sh` and resolve every failure.
12. Complete every behavior test below. Do not report success based only on
    configuration files or diagnostic output.

## Required behavior tests

- On a normal HTTPS page, confirm `Command-S` collapses and expands vertical
  tabs without opening Save Page.
- On a `brave://settings` page, confirm `Command-S` also toggles vertical tabs.
- Confirm two `Command-S` presses return the focused window to its original
  state.
- With two Brave windows, confirm only the focused window changes and that each
  window retains its intended state when focus changes.
- On a normal HTTPS page with a distinctive path, query, or fragment, press
  `Command-Shift-C` and confirm the clipboard contains the complete URL.
- Repeat URL copying on a `brave://settings` page.
- Confirm the **URL copied** alert appears and the clipboard is updated only
  when the copy action succeeds.
- Open three disposable tabs labeled A, B, and C. Close C, then B, then A.
  Confirm three successive `Command-Z` presses reopen A, then B, then C.
- Confirm `Command-Z` replaces Undo while Brave is frontmost, including when a
  webpage text field or the address bar has focus.
- Confirm `Command-Option-S` opens Brave's Save Page dialog.
- In another application, confirm `Command-S`, `Command-Shift-C`, and
  `Command-Z` retain that application's normal behavior.
- Restart both Hammerspoon and Brave, then repeat one toggle and one URL-copy
  test and reopen one disposable tab to verify persistence.

## Failure and rollback

If installation cannot be completed safely:

1. Run `scripts/uninstall.sh` and reload Hammerspoon.
2. Remove the Brave `Save Page As...` App Shortcut through System Settings and
   restart Brave.
3. Restore an installer backup only when necessary, preserving newer unrelated
   user changes.
4. Report the exact failed check and leave recoverable backups in place.

## Development workflow

- Treat `Spoons/BraveToArc.spoon/init.lua` as the runtime source of truth.
- Keep installation and uninstallation idempotent and scoped to marked files or
  blocks.
- Run `sh -n scripts/*.sh tests/*.sh`, `tests/test-install.sh`, and
  `git diff --check` after changes.
- Test Hammerspoon code in the live Hammerspoon runtime, not only with static
  Lua tooling.
- Update the README, changelog, and shortcut registry whenever behavior or
  setup changes.
- Open pull requests as ready for review. Do not create draft pull requests.
- Never commit generated archives, local backups, credentials, or macOS
  preference files.
