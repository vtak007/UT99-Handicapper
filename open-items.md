# Open Items — UT99 Handicapper

## Status

| # | Item | Status |
|---|---|---|
| 1 | Install and test on the FMJ server | Open — not yet installed |
| 2 | Source filename ≠ class name | Accepted — only matters on rebuild |
| 3 | Armor scaling fix (`fix/armor-scaling-incoming`) | Ready — waiting on your in-game test |
| 4–5 | Merge and push the armor fix | Waiting on test, docs and your go-ahead |

## VERIFY

1. Add `Handicap.HandicapMutator` to the server's mutator list (not ServerPackages) and check the `mutate handicap` / `handicapincomingdmg` commands in-game. Confirm that `mutate handicapannounce on` writes `[Handicap.HandicapMutator]` to `HandicapMutator.ini`.
3. Test the rebuilt `Handicap.u` (in `C:\UnrealTournament\System`): with `handicapincomingdmg 200` armor should drop about twice as fast; with `handicap 50` on the attacker, the victim's armor should drop about half as fast. Also check that weapons and armor still show on your HUD, the shield belt flashes once per hit, and picking up a shield belt doesn't break it.

## WATCH

None.

## DECIDE

None.

## BLOCKED

None.

## ACCEPTED

2. The source file `Handicap.uc` declares `class HandicapMutator`; copy it as `HandicapMutator.uc` into the build tree before a rebuild (a build with that copy succeeded on 2026-12-13). The shipped `Handicap.u` is unaffected.

## Git Actions Outstanding

4. Merge `fix/armor-scaling-incoming` into `main`, after the test and the doc update.
5. Push `main`, and delete the merged branch.
