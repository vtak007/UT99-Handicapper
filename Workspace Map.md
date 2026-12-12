---
title: UT99 Handicapper — Workspace Map
type: workspace-map
project: UT99 Handicapper
path: D:\Dropbox\Computing1\BatchFiles_Scripts\Claude Projects\UT99\UT99 Handicapper
repo: vtak007/UT99-Handicapper (public)
tags: [workspace-map, ut99, handicap]
---

# 🗺️ UT99 Handicapper — Workspace Map

> [!NOTE]
> **What this is:** a third-party, server-only UT99 mutator by Chromelium. It lets each player reduce their
> outgoing damage and knockback, or increase the damage they take from other players.

Files: see the **Key Files** table in `CLAUDE.md`. Build and install notes: `CLAUDE.md` and
`README.md`. Features and commands: `README.md`.

## Layout

| Path | What |
|---|---|
| `Handicap.u`, `Handicap.int` | Compiled package and its mutator-list entry (original download) |
| `Source code/Handicap/Classes/Handicap.uc` | Single source file, class `HandicapMutator` |
| `README.md`, `CLAUDE.md`, `MEMORY.md`, `open-items.md` | Project docs |
| `LICENSE` | Author credit and no-restrictions permission |

## Module map

One class, `HandicapMutator extends Mutator`, with `config(HandicapMutator)`. It is loaded from the
mutator list and registers itself with `Level.Game.RegisterDamageMutator` in `PostBeginPlay`.

| Concern | Symbol(s) |
|---|---|
| Damage hook | `MutatorTakeDamage` scales the attacker's outgoing (`HOut`) and the victim's incoming (`HIn`) damage, then calls `NextDamageMutator` |
| Rounding | `ScaleDamage` (probabilistic rounding of the fractional part) |
| Console commands | `Mutate` → `HandleOutgoing` / `HandleIncoming` / `HandleAnnounce` |
| Per-player slots | `FindSlot`, `GetOrCreateSlot` (fixed arrays, `MAX_SLOTS` = 64) |
| Messaging | `Announce` (gated on `bAnnounceHandicap`), `PlayerName` |
| Input parsing | `TrimString`, `IsNumeric` (1–5 digits only) |

```mermaid
flowchart LR
    C[Console: mutate handicap…] --> M[Mutate]
    M --> HO[HandleOutgoing] --> S[(HOut / HIn slots)]
    M --> HI[HandleIncoming] --> S
    M --> HA[HandleAnnounce] --> CFG[(SaveConfig)]
    G[Game damage] --> TD[MutatorTakeDamage]
    S --> TD --> SD[ScaleDamage] --> N[NextDamageMutator]
```

## Data stores & persistence

| Piece | Symbol(s) | Note |
|---|---|---|
| Per-player handicaps | `HPlayer[]`, `HOut[]`, `HIn[]` | Memory only; a slot frees itself when the `PlayerPawn` is destroyed. Lost on map change or reconnect |
| Admin settings | `bAnnounceHandicap`, `MaxIncomingPercent` | `[Handicap.HandicapMutator]` in `System\HandicapMutator.ini`; written only by `HandleAnnounce` via `SaveConfig()` |

## External pieces (outside the repo)

| Piece | Location |
|---|---|
| UCC build workspace | `C:\UnrealTournament\` (not set up yet for this package) |
| Live server | NFOservers VPS, UT `System\` folder (not installed yet; see `open-items.md`) |

## Git

Remote `vtak007/UT99-Handicapper` (public). Make code changes on feature branches, and merge and push
on go-ahead.

## Working notes

| I want to… | Go to |
|---|---|
| Change how damage is scaled | `MutatorTakeDamage`, `ScaleDamage` |
| Add or change a command | `Mutate` and the `Handle*` functions |
| Change limits or defaults | `defaultproperties`, `HandleOutgoing` (0–99), `HandleIncoming` (`MaxIncomingPercent`) |
| Rebuild the package | `CLAUDE.md` → Project Notes (the filename has to be renamed first) |
