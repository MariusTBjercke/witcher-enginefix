---
name: w1-runtime-test
description: Use when a Witcher Engine Fix change has to be seen in the real game - installing a build, asking the owner to close the game, play or reproduce something, reading witcher_enginefix.log, the Lua log, a crash dump or a profile afterwards, and recording the result. Not for offline harness tests or static analysis (w1-dll-patch, w1-game-re).
---

# Testing in the running game

The owner plays while the agent works, the DLL is locked while the game runs, and the game can only
be started through Steam. So each test has to be cheap for them, and the logs have to answer
without them.

Read first: `AGENTS.md` ("Build, test, install", "Working with the owner", "Rules"), and when
`..\witcher-crash-lab` exists, its `AGENTS.md` and `notes/status.md` (what is installed now, what
waits for a test, the game path, dump and profiling workflow).

## Method

1. **Harness first.** The build is harness-tested (`w1-dll-patch`) before the owner is asked
   anything.
2. **Prepare the log.** The change logs a line that proves it ran; turn on the `[debug]` option it
   needs in the installed ini, and say so.
3. **Install.** Ask the owner to close the game, then
   `powershell -ExecutionPolicy Bypass -File tools\install.ps1 -GamePath "<game>"` (or
   `WITCHER_DIR`). It keeps an existing ini, so new keys are added by hand when the test needs them.
4. **Ask for one short test.** What to do, in steps, and what they should notice. They start the
   game through Steam (the crash lab's launcher when monitoring is wanted).
5. **Read the result yourself.** `<game>\System\witcher_enginefix.log` for `applied` and the
   feature's lines, `witcher_enginefix_lua.log` for the Lua side, dumps and profiles in the crash
   lab. Compare with what the change predicted, including lines that should not appear.
6. **Record it.** Update the crash lab's `notes/status.md` and `journal.md` (commit there), and
   write what was seen in game, and when, into the `docs/fixes/` entry.
7. **Report honestly.** "Starts" does not mean the feature worked; a crash that did not happen in
   one session is not proof it is gone.

## Done when

- The owner's report and the logs agree with what the change predicted.
- The `docs/fixes/` entry and the crash lab status say what was verified in game.
- What could not be tested here is named.

## Delegating this pass

Spawn a subagent with: "You are the runtime log reader for Witcher Engine Fix. Load the
`w1-runtime-test` skill, read <log or dump> and compare it with <what the change predicted>.
Report what matched, what did not, and what the log cannot show. Do not edit or commit."
