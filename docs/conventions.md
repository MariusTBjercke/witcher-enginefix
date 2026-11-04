# Conventions

The sibling [witcher2-enginefix](https://github.com/MariusTBjercke/witcher2-enginefix) follows the
same conventions.

## Commits

Plain, descriptive subject lines in English; no Conventional Commits prefixes. Name the fix or QoL
change first, then what changed. A release commit starts with the version and lists what it
contains. Examples:

- `0.8.0: fix 14, fix 15, QoL 8 (Endurance blink and message); stuck watcher ignores a held charge`
- `Fix 12: Shift no longer hides the cursor in the main menu; [debug] mouse_log`
- `research: crash at 0xA6525C (TLSF memory pool corruption)`

One finished fix or QoL change is one commit. Work on `main`; use a short-lived branch only for
an experiment that may be thrown away. Commit the crash lab (`..\witcher-crash-lab`) separately
when its status changed.

## Versions and releases

- Semantic versions. The version lives in two places that must match: the top `## x.y.z` heading
  of `CHANGELOG.md` and `ENGINEFIX_VERSION` in `src/enginefix.c`. `tools/package-release.ps1` and
  `tools/check-repo.ps1` refuse a mismatch.
- Tag `v<version>`; GitHub release title `Witcher Engine Fix <version>`, with
  `dist/WitcherEngineFix-<version>.zip` attached. The zip extracts into the game folder
  (`System/` plus the README and LICENSE).
- Release notes: what the player notices, how to turn each part off, how to upgrade, and the game
  version tested. Follow the style of the owner's other Witcher mods.
- Nexus changelog entries list what changed, nothing else. Update steps ("only this file changed,
  copy it") belong under Install in the mod description, not in the changelog.
- A change to the shared loader (`mod/System/Scripts/testtools.lua`) is released in every mod that
  ships it: witcher-speed-toggle, witcher-quick-loot and this one.
- Publishing (tag, push, GitHub release, Nexus) is the owner's call: ask first.

## Fixes and evidence

- Every runtime change gets a `docs/fixes/` entry, listed in `docs/fixes/README.md`: symptom,
  addresses, original bytes or calls, how it was verified (harness, in game, or only in code), and
  the ini switch that turns it off.
- A fixed game address is a `#define` in `src/enginefix.c`; `tools/address-table.py` keeps
  `docs/addresses.md`.
- Open leads and measurements go to `docs/research.md`.
- Run `tools/check-repo.ps1` before committing.
- Plans, status, handoffs, Nexus drafts and replies to players are personal notes: they go in
  `docs/local/` or `docs/plans/` (both git-ignored) or in the crash lab. Tracked files must not
  depend on them.

## Language

English in code, comments, docs and commit messages. Player-visible texts in all ten game
languages (`docs/fixes/texts.md`). Chat with the owner in Norwegian.
