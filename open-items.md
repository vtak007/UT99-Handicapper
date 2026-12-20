# Open Items — UT99 Handicapper

## Status

| # | Item | Status |
|---|---|---|
| 1 | Check commands on the FMJ server | Open — armor-fix build installed, commands not confirmed |
| 2 | Source filename ≠ class name | Accepted — only matters on rebuild |
| 3 | Armor scaling fix | Watch — tested OK 2026-12-13, waiting on player feedback |
| 4 | Actual vs. handicapped score tracking | Deferred 2026-12-19 — future feature |

## VERIFY

1. Check the `mutate handicap` / `handicapincomingdmg` commands in-game. Confirm that `mutate handicapannounce on` writes `[Handicap.HandicapMutator]` to `HandicapMutator.ini`.

## WATCH

3. Player feedback on the armor scaling fix: armor should drop in line with the handicap, with no HUD, shield-belt or inventory problems.

## DECIDE

4. When to build handicapped score tracking (actual score + frags lost to the handicap, with a snapshot at the frag limit). Draft plan: `~\.claude\plans\7eb0a009-b528-479d-805a-3cc366e51724-drafts\plan-for-review.md`; also consider tracking "what if" armor and health separately for accuracy. Don't share `Handicap Score Explained.md` with players until it's released.

## BLOCKED

None.

## ACCEPTED

2. The source file `Handicap.uc` declares `class HandicapMutator`; copy it as `HandicapMutator.uc` into the build tree before a rebuild (a build with that copy succeeded on 2026-12-13). The shipped `Handicap.u` is unaffected.

## Git Actions Outstanding

None.
