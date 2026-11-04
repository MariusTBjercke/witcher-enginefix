---
name: w1-dll-patch
description: Use when adding or changing a patch in src/enginefix.c - a new fix, QoL change, graphics option or [debug] diagnostic, a call-site or import hook, a byte patch, generated code, or the ini switch and log lines that go with it - and when harness-testing it before install. Not for finding the address (w1-game-re), Lua or NWScript changes (w1-lua-script), or the in-game test (w1-runtime-test).
---

# DLL patch

The DLL writes into a running game. A wrong byte or calling convention kills it, often far from
the patch, so every change follows the same contract and is tested on the original bytes before
the owner ever starts the game with it.

Read first: `AGENTS.md` ("Patch driver rules", "Build, test, install", "Environment pitfalls"),
the `docs/fixes/` entry for the area, and an existing fix of the same shape in `src/enginefix.c`
(a byte patch like fix 1, a call-site hook like fix 4, an import hook like the `Sleep` timing).

## Method

1. **Address as a `#define`** with a comment naming the instruction, then
   `python -I tools/address-table.py`.
2. **Verify the exact original bytes** before writing, and log `applied` or
   `skipped (bytes differ)`. A mismatch turns off only this feature.
3. **Switch it.** A fix gets `FixEnabled("fixN")` (default 1), a QoL change
   `IniFlag("qol", ..., 1)` and must leave the game unchanged until the player uses it, a visual
   change goes in `[graphics]` (default 0), a diagnostic in `[debug]` (default 0). Add the key with
   a comment to `mod/System/witcher_enginefix.ini`.
4. **Hooks keep the convention.** Same calling convention and stack cleanup as the original; reach
   the original through the saved target. When another feature already redirected the same call,
   accept its target (see `g_tTarget`). Use msvcr80/msvcp80 exports for the game's CRT objects.
5. **Timing.** Patches are applied once from `PatchThread` after SteamStub decrypts the code (or
   from `DirectInput8Create`). A hook that must be in place earlier needs a reason in the entry.
6. **Log what proves it.** One line the owner's log will show when the patch runs in game, without
   flooding (rate-limit per second or first N calls).
7. **Build and harness-test.** `build.bat`, then a test exe linked `/FIXED /BASE:0x400000` with the
   original bytes at their addresses (recipe in `AGENTS.md`). Check the patched bytes, and run
   small stubs through hooks where behaviour matters.
8. **Write it down.** The `docs/fixes/` entry (symptom, addresses, original bytes, how verified,
   off switch), its row in `docs/fixes/README.md`, the header comment in `src/enginefix.c`,
   `CHANGELOG.md`, and `README.md` when players notice it.

## Done when

- `build.bat` succeeds and the harness shows the patch applied on the original bytes and skipped on
  others.
- `powershell -ExecutionPolicy Bypass -File tools\check-repo.ps1` passes.
- The change is ready for `w1-runtime-test`, with the log line to look for named.

## Delegating this pass

Spawn a subagent with: "You are the patch checker for Witcher Engine Fix. Load the `w1-dll-patch`
skill and check <fix or diff> in src/enginefix.c: original-byte check, ini switch and default,
calling convention, interaction with other hooks at the same site, log lines, harness coverage.
Report problems most severe first with file:line. Do not edit or commit."
