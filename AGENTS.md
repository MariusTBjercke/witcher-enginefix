# AGENTS.md

Notes for agents and maintainers. User docs are in `README.md`, one page per fix in `docs/fixes/`, open leads in `docs/research.md`.

Sibling project with the same architecture: [witcher2-enginefix](https://github.com/MariusTBjercke/witcher2-enginefix) (The Witcher 2).

## Reading order for a fresh session

1. This file.
2. If the sibling folder `..\witcher-crash-lab` exists, this is the owner's machine: its `AGENTS.md` and `notes/status.md` hold the current state (what is installed in the game, what is waiting for an in-game test, the game path) and the crash/profiling workflow. Keep personal and machine-specific notes there, not in this repo. When a lab finding becomes a fix, document it here in `docs/fixes/` and update `docs/research.md`.
3. If it exists (git-ignored, local only): `docs/local/handoff.md`, the last written session handoff. The crash lab's status is newer when they disagree.
4. `docs/fixes/README.md`, then the entry for the area you touch. Mapped addresses are in `docs/addresses.md`, open leads in `docs/research.md`.

## Working with the owner

They play while you investigate. Installing needs the game closed (the DLL is locked), so build and harness-test first, then ask them to close the game. Effects that need gameplay (a crash, a stutter, a menu) are verified from the logs after they report back.

## Rules

- Never modify `witcher.exe` on disk. Analysis uses a Steamless-unpacked **copy**; game binaries and game data are never committed.
- **No code patches into the running game from ad-hoc scripts** (PowerShell, cdb). Reading memory and flipping engine debug flags (data, verified first) is fine. A probe that changes code goes into the DLL as a `[debug]` option and is harness-tested. Once a PowerShell probe named a helper `Rd`, which is the built-in alias of `Remove-Item` and wins over functions; the byte check failed without stopping the script, a broken jump went in, and the game crashed with the combat lock under investigation. In throwaway PowerShell set `$ErrorActionPreference = 'Stop'` and avoid short function names (`rd`, `rm`, `cp`, `sc`, `gc`...). cdb cannot attach while the crash lab's ProcDump is attached.
- Keep machine paths and Steam IDs out of tracked files (`<game>`, `WITCHER_DIR`, `%USERPROFILE%`); `tools/check-repo.ps1` checks it.
- **Personal notes stay out of git.** Plans, status, handoffs, Nexus drafts and replies to players go in `docs/local/` or `docs/plans/` (both git-ignored) or in the crash lab, and tracked files must not depend on them. Findings others can use go to `docs/fixes/` or `docs/research.md`.
- Publishing (push of a release, tag, GitHub release, Nexus) is the owner's call: ask first.

## Project at a glance

An in-memory engine fix for The Witcher: Enhanced Edition 1.5 (Aurora/Odyssey-derived engine, 32-bit, MSVC 2005 runtime msvcr80/msvcp80, Lua 5.0 UI). It is a `dinput8.dll` proxy: the game imports `DINPUT8.dll` (`DirectInput8Create` only), so a DLL with that name in `System\` loads with the game. It forwards `DirectInput8Create` to the system DLL and patches the engine in memory. `d3d9.dll` is not used as the proxy because DXVK usually occupies it.

| Path | What |
|---|---|
| `src/enginefix.c` | All fixes, the patch driver and the diagnostics. Header comment lists every fix |
| `src/dinput8.def` | Exports `DirectInput8Create` undecorated |
| `mod/` | Mirrors the game folder: `System/witcher_enginefix.ini`, `System/Scripts/enginefix_hook.lua`, `System/Scripts/testtools.lua`, `Data/Override/EngineFix/` (NWScript fixes) |
| `build.bat` | Builds `build/dinput8.dll` and `build/sampler.exe` (MSVC x86; `VCVARS` overrides the vcvars32 path) |
| `tools/install.ps1` | Copies the build and `mod/` into the game (`-GamePath` or `WITCHER_DIR`), keeps an existing ini |
| `tools/package-release.ps1` | Builds and writes `dist/WitcherEngineFix-<version>.zip` (`System/` + `docs/README.txt` + LICENSE); version from `CHANGELOG.md`, must match `ENGINEFIX_VERSION` in `src/enginefix.c` |
| `tools/profiler/` | Sampling profiler and its analysis scripts (below) |
| `tools/luac50.py` | Lua 5.0 `.luc` disassembler; names closures by the field they are stored in. `python -I tools\luac50.py <file.luc> [function filter]` |
| `tools/savetoc.py` | Lists a `.TheWitcherSave` table of contents |
| `tools/witcherres.py` | Game resources: `keys`/`get` (KEY V1.1 + BIFF V1.1 in `Data\`), `erf`/`erfget` (module `.mod`, also a gunzipped save `.sav`), `gff` (dump), `find` (search GFF values) |
| `tools/ncsdis.py` | NCS disassembler; engine routines named from `System\Scripts\nwscriptdefn.nss` (routine = prototype index) |
| `tools/check_texts.py` | Checks the translations (`TEXTS` in `enginefix_hook.lua`) against each language's `.tlk` (the game fonts may only hold the characters the game uses): `python -I tools\check_texts.py <game folder>` |
| `tools/build_ef_ncs.py` | Hand-assembles `mod/Data/Override/EngineFix/ef_q3043_door.ncs` and `ef_lootall.ncs` from the programs in the script (`--check` verifies) |
| `tools/address-table.py` | Writes `docs/addresses.md` from the address `#define`s in `src/enginefix.c` (`--check` verifies) |
| `tools/check-repo.ps1` | The checks a CI would run (no CI here): skill copies, versions, address table, fixes index, shipped ini, `.ncs`, shared loader, tracked files. `-Game <game>` (or `WITCHER_DIR`) adds the translation check, `-Build` runs `build.bat` |
| `tools/sync-agent-skills.ps1` | Copies `.agents/skills` to `.claude/skills` (`-Check` reports drift) |

## Patch driver rules

- **SteamStub:** Steam's `witcher.exe` is wrapped; the code section is decrypted at runtime, after our DLL loads. `PatchThread` polls until fix 1's original bytes are visible (= code decrypted), then applies everything once. `DirectInput8Create` also calls `TryPatch` (code is certainly decrypted by input init). Never launch `System\witcher.exe` directly ("Application load error 5:0000065434"); start through Steam.
- **Every patch verifies the exact original bytes** and logs `skipped (bytes differ)` otherwise. Keep that contract for new fixes.
- Each fix has an ini switch in `[fixes]` (`FixEnabled("fixN")`, default 1); quality-of-life changes (`QoL N`, docs in `docs/fixes/qolN-*.md`) have theirs in `[qol]` (`IniFlag("qol", ..., 1)`) and must leave the game's behaviour unchanged unless the player uses them; opt-in visual changes go in `[graphics]` (default 0, docs in `docs/fixes/graphics-*.md`); diagnostics live in `[debug]` (`IniFlag("debug", ..., 0)`, off unless the ini turns them on; the owner's installed ini has them on).
- Logs: `System\witcher_enginefix.log` (DLL) and `System\witcher_enginefix_lua.log` (Lua hook). The game's working directory is `System\`.
- Call-site hooks: redirect a `CALL rel32` to generated code (`ApplySaveListTiming`) or to a C function with the same calling convention (`ThumbWriteCached`, cdecl). When two features touch one call site, the second must accept the first's target (see `g_tTarget`).
- msvcp80 `std::string` is passed as an object; call `c_str` through the msvcp80 export (thiscall, used as `__fastcall` with a dummy EDX). CRT `FILE*` belongs to msvcr80, so use its exports (`_fileno`, `_get_osfhandle`), never the DLL's own CRT.

## Build, test, install

1. `build.bat`
2. **Harness test before installing.** Patches target absolute addresses, so test programs reproduce the original bytes at those addresses: link the test exe with `/FIXED /BASE:0x400000` and a large static array (e.g. 9 MB) so the image covers `0x420000-0xD00000`, copy the original bytes there, `VirtualProtect` it executable, `LoadLibrary("dinput8.dll")`, then check the patched bytes or run small hand-assembled stubs at the call sites. For anything using the game's CRT, add `#pragma comment(linker, "/manifestdependency:\"type='win32' name='Microsoft.VC80.CRT' version='8.0.50727.9680' processorArchitecture='x86' publicKeyToken='1fc8b3b9a1e18e3b'\"")` and load `msvcr80.dll`/`msvcp80.dll`.
3. Close the game, `powershell -ExecutionPolicy Bypass -File tools\install.ps1 -GamePath <game>`.
4. Launch through Steam and check the log for `applied`.

## Release

1. Bump `## x.y.z` in `CHANGELOG.md` and `ENGINEFIX_VERSION` in `src/enginefix.c`.
2. `powershell -ExecutionPolicy Bypass -File tools\check-repo.ps1`, then `powershell -ExecutionPolicy Bypass -File tools\package-release.ps1` (builds, then zips to `dist/`).
3. Tag `vx.y.z`, `gh release create` with the zip and notes in the style of the owner's other Witcher mods. Ask the owner before publishing. Details in `docs/conventions.md` and the `w1-release` skill.

## Lua side

- `startup.luc` runs `testtools` last (after all GUI classes, including `CListControl` and `gui_new_system_loadpanel`). Retail ships no `testtools`, so the owner's mods share a loader, `System\Scripts\testtools.lua`, which runs a fixed `HOOKS` list of `*_hook.lua` files and skips missing ones. This repo ships **loader version 3** (`mod/System/Scripts/testtools.lua`): version 2 added `enginefix_hook` to `HOOKS`, version 3 wraps `OnReInitAuroraEnd` and replays `keybinding.ini`, because every video mode change replaces the engine's input manager and drops all `bindkey` keys (details in witcher-speed-toggle's AGENTS.md, "Bindings lost on video reinit"; the Alt+Tab device-lost path in `FUN_0053e5e0` calls no Lua and is covered by fix 13 in the DLL, `docs/fixes/fix13-alt-tab-hotkeys.md`; the options path stays with the loader, so the DLL must not replay there too). witcher-speed-toggle (1.2.2) and witcher-quick-loot (1.0.3) ship the same byte-identical version 3; releases before Speed Toggle 1.2.1 and Quick Loot 1.0.2 ship version 1, and installing one of those after this mod disables the Lua part. The DLL logs whether `testtools.lua` lists `enginefix_hook` (`CheckLuaLoader`). Lua 5.0 cannot list a directory, so a loader that discovers `*_hook.lua` by itself is not possible without the DLL.
- `CGuiInGame:PerformGUIActionsOnGameLoadingEnd` is called by the engine (`FUN_00417e50`) once each loading screen has finished, after area transitions and loaded saves. `enginefix_hook.lua` wraps it to run NWScript fixes with `console("runscript <name>")`; a script reports back with `RunClientLua`.
- Quest scripting: CDPR scripts compare `GetQuestCurrentPhaseIndex("<quest file>")` with `GetQuestPhaseIndex("<quest file>", "", "<phase Name>")`; phase names are the `Name` fields in the `.qst` (`witcherres.py gff`). `GetObjectByTag` only sees loaded areas, which is how `q3043_unlock` misses its doors.
- Quick loot (QoL 4) is Witcher Quick Loot's logic under other names (`ef_lootall`, `EngineFix_QuickLoot`), so the two never share a resource or a binding. While `Scripts\quickloot_hook.lua` exists, `enginefix_hook.lua` binds nothing and only unbinds its own `ef_lootall` lines; without it, it also unbinds leftover `runscript lootall` lines. Keep Quick Loot's behaviour and this copy in sync (`docs/fixes/qol4-quick-loot.md`). Lua reads its `[qol]` settings from `witcher_enginefix.ini` itself (`ReadIniSection`).
- Player-visible texts come from `TEXTS` (Lua) and `kDetailTexts` (DLL) in all ten text languages of the game (`docs/fixes/texts.md`); a new text needs all ten, then `tools/check_texts.py`. Lua strings for the GUI are UTF-8, like the `.tlk` strings.
- `makeClass` (in `global.luc`) uses an `__index` function that looks methods up in the class table at call time, so replacing class methods affects existing instances.
- Lua 5.0: varargs via `arg`, `pcall` returns status plus results, `os.clock`/`os.date` exist, the working directory is `System\`.
- Lua 5.0: closures created in a `for` loop share the loop variables (5.1+ gives each iteration its own), so make them in a helper function. Getting this wrong in the `CListControl` wrappers broke the main menu (it opened on the adventure panel with dead clicks).

## Profiling and analysis

- `build\sampler.exe <pid> <seconds> <out.csv> [interval_ms]` suspends each recently active thread, records EIP plus an EBP-chain stack, and appends a module map (`#mod` lines). Build it 32-bit (a 32-bit sampler cannot read 64-bit thread contexts).
- `python -I tools\profiler\timeline.py <csv> <main_tid>`: busy % per 5 s and long busy stretches. The main thread is the process's first thread (earliest start time).
- `tools\profiler\report.py`: per-thread and per-function summary.
- `python -I tools\profiler\stacks.py <csv> [tid] [top]`: the exact chains per thread (timeline.py collapses them to one label). The deepest frame names the waiter's owner, e.g. the alt-tab lag: `ntdll NtWaitForAlertByThreadId <- SleepConditionVariableSRW <- d3d9+0x11f50f <- ... <- dinput8.dll+0x5d8f` = our own Present hook, inside DXVK's `Present`.
- `tools\profiler\dxsym.py <csv> <main_tid> <t0_ms>-<t1_ms> ...`: names d3dx9 time with Microsoft's public `d3dx9_35.pdb` through cdb (downloads it into `.\symbols` unless `--sym` points at a local copy; the owner's copy is in `..\witcher-crash-lab\symbols`).
- `functions.txt` is Ghidra's function list (name and address) for `witcher.exe` 1.5.0.1304; `*_exports.txt` are export tables (`dumpbin /exports`) for nearest-symbol lookups.
- **Pitfalls:**
  - `witcher.exe` is compiled with frame pointer omission, so stacks usually show only the leaf function, and samples in game code rarely have a caller.
  - **Nearest-export names lie for d3dx9/msvcr80**, because most of their code is not exported (this led to fix 3 and to blaming `_wopen`). Name D3DX time by the calling game function, and resolve system DLLs (`kernelbase`, `ntdll`, whose export tables are near complete) for the real API. Known: `ntdll+0x7879c` ZwCreateFile, `kernelbase+0x14e9f0` CreateFileW, `ntdll+0x7a08c` NtWaitForAlertByThreadId, `kernelbase+0x16a153` SleepConditionVariableSRW, `d3d9.dll(DXVK 2.7.1)+0x39d23` frame limiter wait.
  - Measure before fixing: `[debug] savelist_timing` showed the real split (90% Lua) where the profile alone pointed at file I/O.

## Ghidra

The owner's Ghidra project `test` has `/witcher1/witcher.exe.unpacked.exe` (SteamStub removed with Steamless). The ghidra-mcp plugin's HTTP API (`http://127.0.0.1:8089`, schema at `/mcp/schema`) can be called directly with curl when the MCP tools are not exposed, e.g. `/decompile_function?address=...`, `/disassemble_function?address=...`, `/get_xrefs_to?address=...`, `/get_function_by_address?address=...`, `/read_memory?address=...&length=...`, `/search_strings?search_term=...`, `/list_functions`.

## Environment pitfalls (Windows)

- In Git Bash, backslashes inside Python heredocs get mangled; write C or Python with backslashes through a file editor instead of `sed`/heredoc substitutions.
- Executables built in the temp folder run from PowerShell (`& path`), not reliably through `cmd /c`.
- The Edit tool turns `\uXXXX` in new text into the character itself. For the `\u` escapes in `src/enginefix.c` (MSVC reads a file without BOM in the ANSI code page), write them with a script and check the file stays ASCII.
- `vcvars*.bat` may change the working directory; `cd /d %~dp0` after calling it.

## Specialist passes

Project skills live in `.agents/skills/` (read by Codex and other harnesses) and as identical copies in `.claude/skills/` (read by Claude Code). Load the one that matches the work before starting it; when delegating, name the skill in the subagent's prompt. Each skill ends with a ready delegation prompt.

| Skill | Load it when |
| --- | --- |
| `w1-game-re` | finding or proving something inside `witcher.exe` or the game's scripts, or measuring where time goes |
| `w1-dll-patch` | adding or changing a patch, hook, ini switch or diagnostic in `src/enginefix.c`, and harness-testing it |
| `w1-lua-script` | changing `enginefix_hook.lua`, the shared loader, the texts or the `ef_*.ncs` scripts |
| `w1-runtime-test` | installing a build, asking the owner for an in-game test, reading the logs, a dump or a profile |
| `w1-review` | a change looks finished, before commit or release |
| `w1-release` | preparing a version, the zip, GitHub and Nexus |
| `w1-skill-set` | deciding where new knowledge goes, or changing these skills and agents |

Claude Code also has subagents in `.claude/agents/` that preload those skills: `w1-re-analyst` (read-only reverse engineering and profiling, keeps Ghidra and profiler output out of the conversation) and `w1-reviewer`. They are read when a session starts.

- Edit skills in `.agents/skills/` only, then run `tools\sync-agent-skills.ps1` (`-Check` reports drift and exits 1).
- A skill routes and reminds; facts belong in `docs/` and rules in this file. `w1-skill-set` decides where something new goes.
- Subagents report; they do not commit.

## Conventions

See `docs/conventions.md` (commit style, versioning, releases, language).
