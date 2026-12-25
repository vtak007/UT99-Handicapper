# Plan: make the Handicapper 100 times better

**Aim:** players set a handicap once, it stays right for them, and close games prove it works. "100 times" can't be measured, so success means closer final scores and more players keeping a handicap on.

**Stays the same:** server-only, no client download, voluntary, real scores never changed.

## Phase 1: Remember handicaps (biggest gain, build first)
- Today a handicap is lost on every map change and reconnect. Save it on the server and restore it when the player returns.
- Match on player name plus IP address, so nobody can load another player's handicap by copying their name. A changed IP means setting it again.
- Tell the player on joining: "Your 20% handicap is on. Type `mutate handicap 0` to remove it."
- Limit the number of saved players and drop the oldest. The file holds IPs, so it stays out of git.

## Phase 2: Easier to use
- `mutate handicaphelp`: lists the commands with examples.
- `mutate handicapoff`: resets both settings at once.
- Optional setting to limit mid-match changes, so nobody drops their handicap just to win at the end.

## Phase 3: Suggest the right number
- Log each match result with the handicaps used, then `mutate handicapsuggest` recommends a number from the player's recent score gaps.
- Later, an opt-in `mutate handicap auto` makes small changes between matches, never during one, within admin-set limits.

## Phase 4: Show what it cost you
- Build the lost-frags estimate already written up in open item 2: "what if" health, 5-second pause, private upper-left message at match end.

## Phase 5: Close known gaps
- Picking up a shield belt removes the armor probe for up to 0.5 seconds, so hits in that window scale only the damage left after armor. Re-add the probe sooner if a safe hook exists.
- Fix the wrong config section name in the source comment.

## How each phase ships
- Own feature branch, built from a commit, tested locally with bots and a second client, then on the live server with your go-ahead. Docs, merge and push come after you approve the test.
- Check every time: with no handicaps set, damage and scores match the current build.
- First step once approved: confirm in the 469e source how to save data, read a player's IP and detect joins. None of that is checked yet.

## Please decide
- Start with Phase 1 only? I recommend yes, then choose the next phase from player feedback.
- Is storing player IPs on the server OK? Name only is simpler, but anyone using that name would get the handicap.
- Should everyone see handicap suggestions, or only the player? I suggest only the player.
