---
name: w1-game-re
description: Use when Witcher Engine Fix needs something from inside witcher.exe or the game's data - finding or confirming a function, global, struct offset, import slot or call site, explaining a crash address, a stall or a game behaviour, profiling where time goes, or reading the game's Lua (.luc), NWScript (.ncs) or resources. Not for writing the patch itself (w1-dll-patch, w1-lua-script) or for testing in the running game (w1-runtime-test).
---

# Game reverse engineering and measurement

Every patch rests on an address and a contract someone proved, and every speed fix on a
measurement. This role finds them, proves them from the binary or a profile, and leaves them where
the next session does not have to find them again.

Read first: `AGENTS.md` ("Patch driver rules", "Profiling and analysis", "Ghidra", "Rules"),
`docs/addresses.md` (what is already mapped), `docs/research.md` (open leads), and the
`docs/fixes/` entry for the area (`docs/fixes/README.md` lists them). Do not repeat them here.

## Method

1. **Check what is known.** Search `docs/addresses.md`, `docs/fixes/`, `docs/research.md` and
   `src/enginefix.c` for the address or the behaviour before opening Ghidra. The crash lab's
   `notes/journal.md` (`..\witcher-crash-lab`, when present) has what was tried.
2. **Use the unpacked copy.** Ghidra's `/witcher1/witcher.exe.unpacked.exe`; addresses are VAs with
   image base `0x400000`. An Event Log fault offset plus `0x400000` is the Ghidra address.
3. **Find an anchor.** In order of strength: an import slot's callers, a log or format string, a
   Lua binding name (the `.luc` files name the C functions they call; `tools/luac50.py`), an
   address already in `docs/addresses.md`.
4. **Read the contract.** Disassemble as well as decompile: count stack arguments, check `RET`
   against `RET n`, find `this` (`ECX` for thiscall). Look at one or two callers. The game is built
   with frame pointer omission, so a stack from a dump or the sampler usually shows only the leaf.
5. **Measure before fixing a speed problem.** `build\sampler.exe` and `tools\profiler\*.py`; a
   timing hook in the DLL (`[debug]` options) when the profile is ambiguous. Nearest-export names
   in d3dx9 and msvcr80 lie: name that time by the calling game function.
6. **Prove the bytes.** Note the exact original bytes a patch will check, and that the pattern is
   the one at that VA (not a look-alike elsewhere).
7. **Say what is not proven.** "The code reads this way" is not "seen in game". Hand anything that
   needs the running game to `w1-runtime-test`, with the log line that would show it.
8. **Record it.** Confirmed findings go to the `docs/fixes/` entry or `docs/research.md`; new
   addresses become `#define`s in `src/enginefix.c`, then `python -I tools/address-table.py`.

No code patches into the running game from ad-hoc scripts and no live breakpoints: reading memory
is fine, probes that change code go into the DLL as a `[debug]` option and are harness-tested.

## Done when

- Each claim has an address, the bytes or calls behind it, and says whether it was seen in game.
- Measurements name the tool, the scene and the numbers.
- Findings are written to the docs, or listed for the caller to record.

## Delegating this pass

Spawn a subagent with: "You are the reverse engineer for Witcher Engine Fix. Load the
`w1-game-re` skill, then <question>. Report the address, the convention and arguments or the
offset, the bytes that prove it, and what remains unproven. Do not edit repository files and do
not commit."
