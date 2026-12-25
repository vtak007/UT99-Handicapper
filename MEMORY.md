# MEMORY — UT99 Handicapper

## CONFIRMED ROOT CAUSES

- **Armor ignored the handicap** (confirmed 2026-12-13 against exported 469e source). In stock `Pawn.TakeDamage`, and in both IG+ builds' `bbPlayer.TakeDamage`, `Inventory.ReduceDamage` (the armor step) runs before `MutatorTakeDamage`, so armor was always charged for the unscaled hit. 469e has no mutator hook before the armor step. The fix (`HandicapArmorProbe` plus `HandicapMutator.ReplayArmor`) records the hit before armor and redoes the armor step on the scaled damage.

## RULED-OUT THEORIES

- Malware or hidden behaviour in the downloaded `Handicap.zip` was ruled out on 2026-12-12. The source has no URLs, IPs or network classes, runs no console commands, does no file I/O beyond its own `SaveConfig()` (admin-gated), and changes no other players' settings. The compiled `Handicap.u` was parsed and matches the source: one class `HandicapMutator`, standard Core/Engine imports only, and the embedded source is identical to `Handicap.uc`.

## PROJECT CONVENTIONS

- Third-party mutator by **Chromelium**, downloaded from a forum. The author lets anyone modify it however they want, with no restrictions, so a public repo and local changes are fine. Make changes on a feature branch.
- The source file `Handicap.uc` declares `class HandicapMutator`. To rebuild, place it as `HandicapMutator.uc` in the build tree (UCC expects the filename to match the class).
- Install as a plain **mutator** (mutator list), not a ServerActor. It is server-side only, so it does **not** go in `ServerPackages`.
- Config section: `[Handicap.HandicapMutator]` in `System\HandicapMutator.ini` (`config(HandicapMutator)` sets the file; the section is Package.Class). The source comment saying `[HandicapMutator.HandicapMutator]` is wrong. Settings: `bAnnounceHandicap` and `MaxIncomingPercent` (default 1000).
- `.ini` files stay untracked (repo `.gitignore` and the global excludesFile).
- Pre-commit: README/CLAUDE.md are updated only after a change is tested and approved; add a CHANGE LOG entry for every commit.
- `HandicapArmorProbe` is never replicated (`RemoteRole=ROLE_None`), so it must stay at the end of the inventory chain: the owner's client sees a None link where it sits. `EnsureProbe` appends it by hand; never use `AddInventory`/`GiveTo`, which put it at the front. Picking up a shield belt destroys it; the 0.5 s timer re-adds it.

- Handicapped score tracking (deferred, see `open-items.md`): detect match end from `Level.Game.bGameEnded`, not `HandleEndGame`, which `GameInfo.EndGame` calls before `SetEndCams` checks for a tie (confirmed in the stock source). Computing unscaled damage from the victim's real armor undercounts lost frags, and the 100-health cap on pickups can overcount them, so "what if" armor and health should be tracked separately. After a "what if" kill, further hits on that opponent must be ignored for a while, or one long fight counts as several lost frags.

## CHANGE LOG

- 2026-12-24 — Added `100x Improvement Plan.md` (five phases, not approved to build yet).
- 2026-12-24 — Documented handicapped score tracking as a possible future feature (method, private end-of-match message, accuracy factors) in the draft plan; nothing built.
- 2026-12-20 — Standardized the repo: added `.gitignore`; Dependabot alerts on; `main` protected (no force-push or deletion); Wiki and Projects off.
- 2026-12-20 — Confirmed the `handicaplist` build of `Handicap.u` (29,989 bytes) is installed on the live server.
- 2026-12-20 — Added `mutate handicaplist` (open to all players; lists every handicapped player privately to the asker). `Handicap.u` rebuilt (29,989 bytes); merged to `main`.
- 2026-12-19 — `mutate handicapannounce on` and `off` confirmed working on the live server; closed the command-check open item.
- 2026-12-19 — Player feedback confirms the armor fix works on the live server; closed its open item.
- 2026-12-19 — Confirmed the armor-fix `Handicap.u` (28,309 bytes) is installed on the live server.
- 2026-12-19 — Merged the armor fix to `main`; docs updated for it. Added `Handicap Score Explained.md` and deferred handicapped score tracking.
- 2026-12-13 — Handicaps now scale damage before armor (armor probe + silent armor replay), on branch `fix/armor-scaling-incoming`.
- 2026-12-12 — Added an open item (source filename vs class name, unconfirmed until a rebuild).
- 2026-12-12 — Fixed the config section name in the docs to `[Handicap.HandicapMutator]` in `HandicapMutator.ini`.
- 2026-12-12 — Added LICENSE (no-restrictions permission) crediting Chromelium as the author; credited in README and CLAUDE.md.
- 2026-12-12 — Recorded the author's no-restrictions permission; added README.md, CLAUDE.md and Workspace Map.md.
- 2026-12-12 — Repo created; imported the original `Handicap.u`, `Handicap.int` and source; seeded MEMORY.md and open-items.md.
