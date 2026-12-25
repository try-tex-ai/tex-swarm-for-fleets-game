# [Your game]: the brief

This is what the Captain builds from. A person wrote it, and only a person
changes it. Replace everything in [brackets], and delete what does not fit.
Outside the brackets, leave "How the code is laid out" as it is: the checks,
the pictures and the release rely on it.

## The game

[Your game] is a [kind of game], played in a browser with [a mouse, a finger,
the keyboard]. [Two or three sentences: what the player does, and how they win
or lose.]

- **One screen, no menus to learn.** A match takes [three to five minutes].
- [The one thing the player does, over and over.]
- [What pushes back.]
- [What makes it worth a second go.]

### Feel

- Something moves within a tenth of a second of every click.
- You can tell at a glance [what is yours, or what is safe and what is not],
  with colour and with shape, so a colour-blind player can too.
- It runs at 60 frames a second on an ordinary laptop.
- It says what just happened without words.

## How it should look

[A few lines: the mood, the colours, what a stranger should notice first.]

The art director gives each of these 1 to 5, from the pictures. 3 is a good
browser game; 5 is a picture people send to a friend.

1. **Stop and look.** Would a still from this scene make a stranger ask what
   it is?
2. **Weight.** Do things have size, light and force?
3. **One world.** Does everything belong together, as one hand would have
   drawn it?
4. **Read at a glance.** [What is yours, how much of it, and who is winning?
   Or for one player: where you are, what to do next, and how it is going?]

The fourth matters as much as the first.

## Ours alone

- **No code from another game,** and none copied from memory. No library
  either: plain JavaScript, HTML and CSS.
- **No art, sound or font files.** Everything is drawn in code on a canvas.
- **No name from another game, film or book.**
- Do not look up, describe or imitate a particular game's looks, levels or
  numbers.

## How the code is laid out

These are fixed, because the checks and the pictures rely on them.

- **`game/`** is the whole game, and is published as it is. It runs from
  `game/index.html` on a plain file server, with no build step.
- **One file per piece.** Where there will be several of a kind, such as
  enemies or levels, each is one file with everything about it, and a line in
  an `index.js` beside it. Adding one changes nothing else but a scene to
  show it.
- **The rules know nothing of the screen.** They run in Node with no
  browser, in fixed steps of a sixtieth of a second, from a seed. The same
  seed and orders give the same match, every time.
- **`npm test`** runs every check with Node's own test runner, needs no
  network, installs nothing, and takes under a minute. It includes [the
  computer playing against itself, or a scripted player finishing the game].
- **`scenes.json`**, at the root, lists up to 12 fixed scenes, each `{"name",
  "seed", "ticks", "about"}`. `game/index.html?scene=NAME&seed=N&step=1`
  opens one standing still, and sets `window.game` to `{ready: true, tick,
  advance(n)}`, where `advance(n)` runs exactly `n` steps, draws once and
  returns the new tick. The same scene and seed always draw the same picture.
  A scene stays for good: a later round never renames or removes one.
- **`.github/CHECKS.md`** says which checks a change must pass, how to look
  at its pictures, and how to release.
- **`GUIDE.md`** tells a coder how to add a piece, with one worked example.
- **`swarm/`** is the Captain's: notes, backlog and log.
- **`.github/`** is a person's. No agent changes it.

## Round 1: it works

A person opens the page and plays a whole match with no instructions.

1. [The smallest version that is a whole game: one map or level, one kind of
   each thing.]
2. [What pushes back, good enough to beat someone who does nothing, and to
   lose to someone who pays attention.]
3. A start, an end that says [who won, or how you did] and why, and a way to
   play again.
4. Everything under "How the code is laid out", with three scenes: the
   opening, [the busiest moment], and [the moment that matters most].
5. Tests for the rules, for a match repeating from its seed, and for 20
   matches [the computer, or a scripted player,] plays that all end.

Not in round 1: [a second kind of anything, sound, more maps, settings].

## Later rounds

Whatever the player asks for, once they have played.

## What good looks like

A stranger plays it twice. If a thing on the list would not help with that,
it can wait.
