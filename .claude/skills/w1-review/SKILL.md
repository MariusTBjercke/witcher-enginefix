---
name: w1-review
description: Use when a Witcher Engine Fix change looks finished and before it is committed or released - checks DLL patches, Lua and script changes, switches and docs against the definition of done, runs tools/check-repo.ps1, and looks for what the author missed. Not for making the change (w1-dll-patch, w1-lua-script) or running the release steps (w1-release).
---

# Review

There is no CI, every behaviour test needs the game, and a wrong byte kills it. This role is the
check that would otherwise not happen.

Read first: `AGENTS.md` ("Patch driver rules", "Lua side", "Rules"), `docs/conventions.md`
("Fixes and evidence"), and the diff.

## Method

1. **Run `powershell -ExecutionPolicy Bypass -File tools\check-repo.ps1`**, with `-Game "<game>"`
   when an install is at hand and `-Build` when C changed.
2. **Every patch site.** The DLL checks the full original byte pattern before it writes, a mismatch
   logs and turns off only that feature, and the address is a `#define` in `docs/addresses.md`.
3. **Hooks.** Calling convention and stack cleanup match the original, the original is reached
   through the saved target, and two features at one call site work in either order.
4. **Off switch.** The ini key exists in `mod/System/witcher_enginefix.ini` with the right section
   and default, and with it off the game runs as before. QoL changes do nothing until used.
5. **Lua.** Lua 5.0 pitfalls (closures in loops, `arg`), texts in all ten languages, the shared
   loader untouched or released in all three mods.
6. **Other players' setups.** DXVK or Windows' d3d9, full screen or windowed, the other Witcher
   mods installed or not, Steam or GOG (untested there: on other bytes a patch must skip itself
   and log it, never crash).
7. **Docs.** The `docs/fixes/` entry and its row in `docs/fixes/README.md`, the header comment in
   `src/enginefix.c`, `CHANGELOG.md`, `README.md` and `docs/README.txt` when players see it.
8. **Claims.** Every "fixed" or "verified" matches what was seen: in game, in the harness, or only
   in code.
9. **Tracked files.** No machine paths, Steam IDs, game files, or text from personal notes.

## Done when

- `tools\check-repo.ps1` passes.
- Findings are listed most severe first with file:line, or the report says none were found.

## Delegating this pass

Spawn a subagent with: "You are the reviewer for Witcher Engine Fix. Load the `w1-review` skill
and review <commit range or diff>. Report defects most severe first with file:line and what would
go wrong in game, then anything unverified. Do not edit or commit."
