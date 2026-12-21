# UT99 Handicapper — Project Instructions

Third-party, server-only UT99 mutator that lets players handicap their own outgoing or incoming
damage. See `README.md` for features, install and commands. Follow the shared rules in `../CLAUDE.md`
and the global `~/.claude/CLAUDE.md`; do not duplicate them here.

## Key Files

| File | Purpose |
|---|---|
| `Handicap.u` | The compiled package, built from the source here (includes the armor fix and `handicaplist`). This is the file to install on the server. |
| `Handicap.int` | Mutator-list entry (`Handicap.HandicapMutator`). |
| `Source code/Handicap/Classes/Handicap.uc` | Source for class `HandicapMutator`. |
| `Source code/Handicap/Classes/HandicapArmorProbe.uc` | Invisible per-player item that records each hit before armor, for `ReplayArmor`. |
| `Handicap Score Explained.md` | Plain-language explainer for players. Describes a planned feature that isn't built yet. |
| `LICENSE` | Author credit (Chromelium) and the no-restrictions permission. |
| `README.md` | Features, install, commands and configuration. |
| `open-items.md` | Outstanding checks and git actions. |
| `MEMORY.md` | Root causes, ruled-out theories, conventions and change log. |
| `Workspace Map.md` | Layout, symbol map and external pieces. |

## Project Notes

- **License:** the original author, Chromelium, allows anyone to modify it however they want, with no
  restrictions, so the public repo and local changes are fine. Keep the credit in `LICENSE` and `README.md`.
- **Install as a plain mutator**, not a ServerActor. It's server-side only, so it must not be added to
  `ServerPackages`.
- **The source filename doesn't match the class name**: `Handicap.uc` declares `class HandicapMutator`.
  Before rebuilding with `ucc make`, put the source at `Handicap\Classes\HandicapMutator.uc` in the
  build tree, because UCC expects the filename to match the class. Keep the package name `Handicap` so
  `Handicap.int` stays valid.
- **Build:** copy the classes to `C:\UnrealTournament\Handicap\Classes\`, add `EditPackages=Handicap`
  to the local `UnrealTournament.ini`, then run `ucc make` from `C:\UnrealTournament\System`. Delete
  the old `Handicap.u` first, and confirm the file actually changed.
- **Per-player state is in memory only:** fixed arrays keyed by `PlayerPawn`, cleared on map change or
  reconnect. The only config write is `SaveConfig()` in `HandleAnnounce`, which is admin-gated.
