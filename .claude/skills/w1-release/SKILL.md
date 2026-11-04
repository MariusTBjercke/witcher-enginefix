---
name: w1-release
description: Use when preparing a Witcher Engine Fix release - bumping the version, changelog and player docs, building the zip, the GitHub release, and the Nexus page text and changelog; also when a shared loader change has to ship in the sibling mods. Not for deciding whether a change is ready (w1-review).
---

# Release

A release goes to GitHub and Nexus, which must agree, and players install it over older versions
with other mods beside it. This role keeps the steps in order and nothing outward-facing happens
without the owner.

Read first: `AGENTS.md` ("Release"), `docs/conventions.md` ("Versions and releases") and, when
present, the local `docs/local/nexus.md` and the previous `docs/local/release-<version>.md`.

## Method

1. **Check it is ready.** `w1-review` has passed, the owner has played the build, and anything
   unproven is named in the notes.
2. **Version.** The top `## x.y.z` of `CHANGELOG.md` and `ENGINEFIX_VERSION` in `src/enginefix.c`
   move together.
3. **Player text.** `CHANGELOG.md`, `README.md` ("What it fixes", "Configuration"),
   `docs/README.txt` (shipped in the zip) and the comments in `mod/System/witcher_enginefix.ini`.
4. **Package.** `powershell -ExecutionPolicy Bypass -File tools\package-release.ps1` builds and
   writes `dist/WitcherEngineFix-<version>.zip`. List its contents and record size and SHA-256
   locally.
5. **Publish, on the owner's word.** Commit, tag `v<version>`, push and
   `gh release create v<version> dist\WitcherEngineFix-<version>.zip --title "Witcher Engine Fix <version>"`
   with notes in the style of the owner's other Witcher mods. Each step is outward-facing: ask
   first, even when the last release went the same way.
6. **Nexus.** The owner uploads. Prepare the text in `docs/local/nexus.md`: the changelog entry
   lists changes only (update steps go under Install in the description), the Version field, the
   previous file archived.
7. **Sibling mods.** If `testtools.lua` changed, Speed Toggle and Quick Loot need a release with
   the same bytes.
8. **Afterwards.** Update the crash lab's `notes/status.md` (released, installed).

## Done when

- `tools\check-repo.ps1` passes on the tagged commit.
- The zip's version, the tag, the GitHub release and the Nexus page all match.

## Delegating this pass

Spawn a subagent with: "You are the release checker for Witcher Engine Fix. Load the `w1-release`
skill and check that <version> is ready: version fields, changelog, README text, ini comments and
zip contents. Report what is missing. Do not edit, tag, push or publish."
