# Dirty Tricks

World of Warcraft Retail addon (Lua), published on CurseForge. It keeps macros for Tricks of the Trade (Rogue) and Misdirection (Hunter) pointed at the right tank.

## Layout
- `Core.lua`: tank detection, macro updates, events and slash commands.
- `Settings.lua`: the settings window.
- `Minimap.lua`: the minimap icon.
- `Profiles.lua`: default profiles, reserved for later use.
- `SecureButtons.lua`: deprecated. Don't build on it.
- `Libs/`: third-party libraries. Don't edit them.
- `Dirty-Tricks.toc`: metadata and load order.

## Conventions
- Two-space indent. Keep functions `local` unless another file needs them.
- Saved settings live in `SARDB`. Give new settings a default, and don't rename existing keys: players already have saved data.
- The Sneaky Assistant addon uses `SARDB` and the `/dirtytricks` command handler (`SlashCmdList["SAR"]`). Point out any change that could break it.
- Macros can't be edited in combat. Keep the existing queued-update behavior.
- Keep solo, party, raid and Delve behavior separate. A fix for one must not change the others.
- Never invent an API, event or spell ID. If you can't confirm one, say so.

## Versions and releases
- The version appears in `Dirty-Tricks.toc`, `Core.lua`, `Settings.lua` and `README.md`. Change all four together, and only when asked.
- Record player-facing changes under `## Unreleased` in `CHANGELOG.md`.
- Pushing a `v*` tag publishes to CurseForge. Never create or push a tag unless the user asks for a release.
- Add new development-only files to the `ignore` list in `.pkgmeta`.

## Finishing a task
- Change only what the task needs, and match the code around it.
- There are no automated tests. Say plainly that the change is untested, and list what to check in game: Rogue or Hunter, and solo, party, raid or Delve.
- List the files changed.
- Don't commit or push unless the user asks.
