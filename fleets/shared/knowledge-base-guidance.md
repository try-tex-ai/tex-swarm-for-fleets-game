The agents on this knowledge base build Fleets, a small browser game, in
rounds. Keep what would help in the next round, whatever that round builds.

Keep these pages, and list each in index.md with what it covers:

- **player.md**: what the player likes, dislikes and has ruled out, as they
  said it. Their word stands until they change it: then keep the newer, and
  say what it replaced. Only a person's own words count: in chat, or in the
  message that started a `captain` session, whose source is that session.
  Never what an agent supposes a player would like.
- **fairness.md**: what makes a match fair and fun: each number that was
  tried, what it did to the length and evenness of matches, and how it was
  measured. A number without its measurement is not worth a line.
- **building.md**: how the game is built, where that is not plain from
  BRIEF.md, GUIDE.md or the code: why a part is the way it is, what was tried
  and dropped, and what makes the tests or the pictures fail for no reason of
  the change's.
- **mistakes.md**: what reviews and checks caught, or missed, as a rule the
  next coder can follow and the next reviewer can look for. Merge repeats
  into one line and count them. Name the kind of mistake, not who made it.

Start another page only when a subject outgrows its page.

%{ if build == "claude" ~}
The first pages come from rounds before this knowledge base, so their lines
name a pull request, a round or BRIEF.md instead of a session. Keep such a
line until a session or a person shows it is wrong.

%{ endif ~}
The game's repository keeps the rest, so leave it out: what each round
decided, what is left to do and the log of pull requests are in its `swarm/`
folder, how to add to the game is in GUIDE.md, and the rules are in BRIEF.md.
Say where to look, and never copy them. When a page and BRIEF.md disagree,
BRIEF.md is right: mend the page.

Say "the player", never a person's name or address: the agents write in a
public repository. Your source for a line is the one place a name may stand.
