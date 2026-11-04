---
name: w1-lua-script
description: Use when changing the Lua or NWScript side of Witcher Engine Fix - mod/System/Scripts/enginefix_hook.lua (GUI wrappers, menu buttons, quick loot, Continue, the TEXTS translations), the shared loader testtools.lua, or the hand-assembled ef_*.ncs scripts in mod/Data/Override/EngineFix - or when a menu breaks after such a change. Not for patches in the DLL (w1-dll-patch) or for the in-game test (w1-runtime-test).
---

# Lua and NWScript changes

The GUI is Lua 5.0 running inside the game, shared with the owner's other mods through one loader.
A slip here opens the main menu on the wrong panel or kills every mod's hotkeys, and nothing
compiles it beforehand. This role keeps those changes small, switchable and in sync.

Read first: `AGENTS.md` ("Lua side"), the `docs/fixes/` entry for the area (`qol2`, `qol4`,
`qol7`, `the-source-door`, `texts`, `save-list`), and the game's own `.luc` for the class you wrap
(`python -I tools\luac50.py <file.luc> [filter]`).

## Method

1. **Read the game's code first.** Disassemble the `.luc` you wrap; note the method names and the
   order the engine calls them. `makeClass` looks methods up at call time, so a wrapper affects
   existing instances.
2. **Lua 5.0 rules.** Varargs through `arg`; closures made in a `for` loop share the loop
   variables, so build them in a helper function.
3. **Switch it.** A QoL change reads its `[qol]` key from `witcher_enginefix.ini`
   (`ReadIniSection`) and leaves the game unchanged when off. Log to
   `witcher_enginefix_lua.log`.
4. **Texts in all ten languages.** A player-visible string goes into `TEXTS` for every language,
   then `python -I tools\check_texts.py <game>` (or `tools\check-repo.ps1 -Game <game>`).
5. **NWScript.** `ef_*.ncs` are built by `python -I tools\build_ef_ncs.py`; change the program in
   that script, rebuild, `--check`, and read the result with `tools\ncsdis.py`. Resrefs are at
   most 16 characters.
6. **Shared loader.** `mod/System/Scripts/testtools.lua` must stay byte-identical with
   `..\witcher-speed-toggle` and `..\witcher-quick-loot`. A loader change bumps its version comment
   and ships in all three mods (`docs/conventions.md`).
7. **Quick loot.** Keep QoL 4 in step with Witcher Quick Loot's behaviour, under its own names
   (`docs/fixes/qol4-quick-loot.md`).

## Done when

- `tools\check-repo.ps1` passes (loader identical, `.ncs` up to date; with `-Game`, texts fit).
- The owner has opened the menus the change touches, and `witcher_enginefix_lua.log` shows the
  expected lines (`w1-runtime-test`).

## Delegating this pass

Spawn a subagent with: "You are the Lua and script reviewer for Witcher Engine Fix. Load the
`w1-lua-script` skill, read the diff of mod/System/Scripts and tools/build_ef_ncs.py, and check
Lua 5.0 pitfalls, the [qol] switch, texts in all ten languages, the shared loader and the .ncs
build. Report problems most severe first with file:line. Do not edit or commit."
