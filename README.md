# UT99 Handicapper

A server-side **handicap mutator** for Unreal Tournament 99. It lets each player voluntarily weaken
themselves: they can lower the damage and knockback their weapons deal to other players, or raise the
damage other players deal to them. It's useful for evening out matches between players of very
different skill.

Created by **Chromelium** and shared on the UT99 forums. The author allows anyone to modify it however
they want, with no restrictions (see `LICENSE`). This repo holds a modified version: handicaps now scale
damage before armor, and `mutate handicaplist` was added (see Features). The original download is in the git history.

## Features

- **Outgoing handicap**, set with `mutate handicap <0-99>`: reduces your weapons' damage **and**
  knockback against other players by that percentage.
- **Incoming handicap**, set with `mutate handicapincomingdmg <100-max>`: multiplies the damage other
  players deal to you (100 = normal, 200 = double).
- **Armor follows the handicap.** Damage is scaled before armor absorbs it, so armor wears down in line
  with the handicap. (In the original, armor was always charged for the full, unscaled hit.)
- **Self-damage and world damage are never changed**, so rocket jumps behave normally.
- **Optional public announcements** whenever a player changes their handicap. An admin can toggle
  them.
- **See who is handicapped** with `mutate handicaplist`: anyone can list every handicapped player's
  settings.
- **Chains properly with other damage mutators.** It calls the next damage mutator, so the rest of the
  mutator stack isn't affected.
- **Fractional damage is rounded probabilistically**, so fast-firing weapons still deal the correct
  average damage.

A handicap lasts through deaths and respawns. It is lost on disconnect/reconnect and on map change.

## Install

Server-only: clients don't need it, so leave it **out of `ServerPackages`**.

1. Copy `Handicap.u` and `Handicap.int` to the server's `System\` folder.
2. Add it to the server's mutator list as `Handicap.HandicapMutator`. It's a plain mutator, not a
   `ServerActor`.
3. Restart the server or change the map.

## Commands

Type these in the in-game console.

| Command | Who | Effect |
|---|---|---|
| `mutate handicap` | Anyone | Shows your outgoing handicap |
| `mutate handicap <0-99>` | Anyone | Sets your outgoing handicap (0 = none) |
| `mutate handicapincomingdmg` | Anyone | Shows your incoming damage multiplier |
| `mutate handicapincomingdmg <100-max>` | Anyone | Sets your incoming damage multiplier (100 = normal) |
| `mutate handicapannounce` | Anyone | Shows whether announcements are on |
| `mutate handicapannounce <on\|off>` | Admin | Turns announcements on or off and saves the setting |
| `mutate handicaplist` | Anyone | Lists every player with a handicap and their settings (only you see it) |

## Configuration

The settings are in the `[Handicap.HandicapMutator]` section of `System\HandicapMutator.ini`. `.ini` files are not tracked in this
repo.

| Setting | Default | Meaning |
|---|---|---|
| `bAnnounceHandicap` | `False` | Tell everyone when a player sets or changes a handicap |
| `MaxIncomingPercent` | `1000` | Highest value allowed for `handicapincomingdmg` (values below 100 reset to 1000) |

## Planned

- **Handicapped score** (not built yet): an estimate of what a player would have scored without their
  handicap. `Handicap Score Explained.md` describes the idea in plain language.

## Requirements

- UT99 (written for v469).
- Supports up to 64 handicapped players at a time.

## Credits and license

The Handicap mutator was created by **Chromelium**. It may be used, modified and redistributed with no
restrictions; see `LICENSE`.
