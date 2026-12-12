# MEMORY — UT99 Handicapper

## CONFIRMED ROOT CAUSES

None.

## RULED-OUT THEORIES

- Malware or hidden behaviour in the downloaded `Handicap.zip` was ruled out on 2026-12-12. The source has no URLs, IPs or network classes, runs no console commands, does no file I/O beyond its own `SaveConfig()` (admin-gated), and changes no other players' settings. The compiled `Handicap.u` was parsed and matches the source: one class `HandicapMutator`, standard Core/Engine imports only, and the embedded source is identical to `Handicap.uc`.

## PROJECT CONVENTIONS

- Third-party mutator by **Chromelium**, downloaded from a forum. The author lets anyone modify it however they want, with no restrictions, so a public repo and local changes are fine. Make changes on a feature branch.
- The source file `Handicap.uc` declares `class HandicapMutator`. To rebuild, place it as `HandicapMutator.uc` in the build tree (UCC expects the filename to match the class).
- Install as a plain **mutator** (mutator list), not a ServerActor. It is server-side only, so it does **not** go in `ServerPackages`.
- Config section: `[Handicap.HandicapMutator]` in `System\HandicapMutator.ini` (`config(HandicapMutator)` sets the file; the section is Package.Class). The source comment saying `[HandicapMutator.HandicapMutator]` is wrong. Settings: `bAnnounceHandicap` and `MaxIncomingPercent` (default 1000).
- `.ini` files stay untracked (global excludesFile).
- Pre-commit: README/CLAUDE.md are updated only after a change is tested and approved; add a CHANGE LOG entry for every commit.

## CHANGE LOG

- 2026-12-12 — Added open item #2 (source filename vs class name, unconfirmed until a rebuild).
- 2026-12-12 — Fixed the config section name in the docs to `[Handicap.HandicapMutator]` in `HandicapMutator.ini`.
- 2026-12-12 — Added LICENSE (no-restrictions permission) crediting Chromelium as the author; credited in README and CLAUDE.md.
- 2026-12-12 — Recorded the author's no-restrictions permission; added README.md, CLAUDE.md and Workspace Map.md.
- 2026-12-12 — Repo created; imported the original `Handicap.u`, `Handicap.int` and source; seeded MEMORY.md and open-items.md.
