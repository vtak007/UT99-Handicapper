# Actual Score vs. Handicapped Score

*Planned feature: this isn't on the server yet.*

## The short version

- **Actual score** is the number on the scoreboard. It decides who wins. Nothing changes that.
- **Handicapped score** is our best guess at what a player would have scored **without** their handicap.

It's a "what if?" number, just for fun and bragging rights.

## What does a handicap do?

A handicap makes your weapons weaker on purpose, so a strong player and a newer player can have a
closer game.

With a handicap of 20, your weapons do 20% less damage. A shot that normally does 50 damage does 40.

## What is a "lost frag"?

Say you have a handicap of 20, and you hit a player who has 100 health:

1. You land two shots that normally do 50 damage each. That's 100 damage, so they'd be dead.
2. With your handicap, each shot only does 40. That's 80 damage, so they still have 20 health left.
3. They run away, and somebody else finishes them off.

You did enough to earn that frag, but your handicap took it away. That's a **lost frag**.

The server does this math on every hit. It remembers how much damage your handicap removed and
notices when a player *would* have died.

**What if you finish them off yourself?** Then you got the frag, and it's already in your score. It
doesn't count twice.

## Adding it up

> **Handicapped score = actual score + lost frags**

If you scored 24 and had 3 lost frags, your handicapped score is **27**.

## What if the game ends at 30 frags?

Nobody can score more than 30, so extra frags mean you would have reached 30 **sooner**.

Think of a race. If you run with a heavy backpack and still win, then without the backpack you'd have
crossed the finish line earlier, and the other runners would have been further behind.

So the server watches for the moment your actual score plus your lost frags reaches 30. It takes a
snapshot of everyone's score right then.

- **Real result:** you win 30 to 25.
- **Snapshot:** when you would have hit 30, the other player only had 22.
- **What it tells you:** without the handicap, you'd have won about **30 to 22**.

You could even lose the real game and find out you probably would have won without the handicap. The
real result still stands.

## Is it exact?

No, it's a good estimate. The server can't know everything that would have changed, such as:

- what you would have done with the time you saved by getting frags faster
- whether a player you would have fragged went on to frag you instead
- whether a player grabbed health that they wouldn't have been alive to grab

The estimate will usually be a little **low**, so it shouldn't make anyone look better than they
really are.

## Quick questions

**Does it change the real score or the winner?** No, never.

**What if I don't use a handicap?** Then you have no lost frags, and both scores are the same.

**What if I change my handicap during the game?** That's fine. Each hit uses the handicap you had at
that moment.

**Do rocket jumps count?** No. Damage you do to yourself isn't changed by the handicap.
