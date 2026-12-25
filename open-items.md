# Open Items — UT99 Handicapper

## Status

| # | Item | Status |
|---|---|---|
| 1 | Source filename ≠ class name | Accepted — only matters on rebuild |
| 2 | Actual vs. handicapped score tracking | Deferred 2026-12-24 — possible future feature |
| 3 | 100x improvement plan | Waiting on your approval |

## VERIFY

None.

## WATCH

None.

## DECIDE

2. When to build handicapped score tracking (actual score + frags lost to the handicap, with a snapshot at the frag limit). Draft plan: `~\.claude\plans\7eb0a009-b528-479d-805a-3cc366e51724-drafts\plan-for-review.md` (its 2026-12-24 update has the preferred "what if" health method, private end-of-match message and accuracy factors). Don't share `Handicap Score Explained.md` with players until it's released.
3. Whether to approve `100x Improvement Plan.md`, and which phase to start with (Phase 1, remembering handicaps, is recommended).

## BLOCKED

None.

## ACCEPTED

1. The source file `Handicap.uc` declares `class HandicapMutator`; copy it as `HandicapMutator.uc` into the build tree before a rebuild (a build with that copy succeeded on 2026-12-13). The shipped `Handicap.u` is unaffected.

## Git Actions Outstanding

None.
