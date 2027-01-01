# What these agents can and cannot do

They write code, merge it and publish it, and no person approves any of that.
We accepted this for a small game in a repository of its own. Read this before
you point them at anything else.

## What GitHub stops

- **The agents write to one repository.** They act as Tex's GitHub App, with a
  token for the repositories their project has, which is the game's alone. Tex adds
  it to their requests outside the sandbox, so no agent ever holds it. Like
  anyone, they can read any public repository.
- **They cannot change the checks or the rules.** The app has no access to
  workflows or administration.
- **`main` takes only pull requests** that are up to date and passed both
  checks: the tests, and the pictures. No force push, no deleting it.
- **`live`, which is what people play, takes only commits of `main`** whose
  checks passed there. It moves forward only.

## What GitHub does not stop

- **Any agent can merge its own change, and release it, once the checks
  pass.** They all act as one app, so GitHub cannot tell the reviewer from a
  coder. That a coder waits for a review, and that only the Captain releases,
  rests on their instructions. A model can fail to follow them.
- **The checks are only as good as the tests, and the agents write those.** An
  agent can weaken a test in the change it is meant to catch, or empty
  `scenes.json`, which leaves the pictures check nothing to fail on. The
  reviewer is told to send that back.
- **An agent can fake a picture:** it can push to the `pictures` branch.
- **The Captain releases without asking you.** What it releases is on the
  public internet a few minutes later.

If you want a person's approval on every change, set three things in the `main`
ruleset: **Required approvals** to 1, **Dismiss stale pull request approvals
when new commits are pushed**, and **Require approval of the most recent
reviewable push**. Without the last two, an agent could push more after you
approved. A pull request's author cannot approve it on GitHub, and the author
is always the app, so no agent can. Then:

- change step 4 in `agents/reviewer.md` and "Ending the round" in
  `agents/captain.md` to ask you instead of merging;
- expect to approve again when `main` moves and a branch is brought up to date;
- your own pull requests need someone else's approval too, unless you add
  yourself to the ruleset's bypass list.

## What the reviewer is

Another model, reading the change. It caught real things for us, such as marks
too small to read that had passed every automatic check. It also missed
things. It never saw that nobody could win our Easy level, because nobody had
asked it to look. It is not a security review.

## What Tex holds

- **Only members of your Tex org can write to `captain`,** and no one but an
  admin to the others. `senders` in `main.tf` says who may
  give work to whom, and Tex refuses the rest.
- **Whoever has the project can push, merge and release.** They can change the
  Captain's instructions, or add an agent of their own there. So give it only to
  people you would let do that, in the project's **Settings, Who has it**. Only an
  admin gives another project the repository: look that General does not have it.
- **The reviewer and the art director can give no one work.** Tex refuses the
  call.
- **The network.** The sandboxes reach Tex, `github.com`, `api.github.com`,
  `uploads.github.com`, `codeload.github.com` and `*.githubusercontent.com`, and
  nothing else.

## What the agents read

**Anyone can write an issue or a comment on a public repository.** The agents
are told to take instructions only from the player and from each other, and to
weigh a pull request's text as text. That is an instruction too, not a wall. A
stranger's words could still sway one. It could then do what is listed above,
delete the repository's other branches, spend the org's credit, and report
something false that the curator files for later rounds to read. Give the
project the game alone, and look over the knowledge base's history now and then.

**Put nothing private in the repository, or in what you tell the Captain.** It
writes notes about each round there. It is told to say "the player" and never
your name, but once a public commit has been fetched it cannot be taken back.
