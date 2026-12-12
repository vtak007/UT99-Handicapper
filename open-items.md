# Open Items — UT99 Handicapper

## Status

| # | Item | Status |
|---|---|---|
| 1 | Install and test on the FMJ server | Open — not yet installed |
| 2 | Source filename ≠ class name | Accepted — only matters on rebuild |

## VERIFY

1. Add `Handicap.HandicapMutator` to the server's mutator list (not ServerPackages) and check the `mutate handicap` / `handicapincomingdmg` commands in-game. Confirm that `mutate handicapannounce on` writes `[Handicap.HandicapMutator]` to `HandicapMutator.ini`.

## WATCH

None.

## DECIDE

None.

## BLOCKED

None.

## ACCEPTED

2. The source file `Handicap.uc` declares `class HandicapMutator`; rename it to `HandicapMutator.uc` before any rebuild (not yet confirmed with `ucc make`). The shipped `Handicap.u` is unaffected.

## Git Actions Outstanding

None.
