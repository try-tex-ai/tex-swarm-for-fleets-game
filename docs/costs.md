# What it costs

**This spends real money, and the more agents work at once the faster it
goes.** Here is what our swarm cost to build
[Fleets](https://github.com/try-tex-ai/fleets), a small strategy game for the
browser. Every figure is what Tex charged: the models' list price plus 15%,
and $0.01 for each minute an agent ran. Each is rounded, so a table can be a few
cents off its total.

## Rounds 1 to 3: $31.15

| Round | What came of it | Cost |
|---|---|---:|
| 1 | A game that works | $11.34 |
| 2 | Shields, difficulty levels, build speed | about $14.50 |
| 3 | An Easy level a person can win | about $5.30 |

| Agent | Model | Cost |
|---|---|---:|
| `engine-coder` | Opus | $19.96 |
| `captain` | Opus | $8.08 |
| `reviewer` | Sonnet | $2.28 |
| `ship-coder-haiku` | Haiku | $0.26 |
| `ship-coder-luna` | GPT-6 Luna | $0.25 |
| `reviewer-luna`, a trial | GPT-6 Luna | $0.21 |
| the curator | Haiku | $0.08 |

The two agents on Opus were 90% of it.

**Yours will differ.** Those rounds had no `graphics-coder` and no
`art-director`, which this swarm has, both on Opus. And the Claude agents then
ran Opus 5.5, Sonnet 5.5 and Haiku 5.5, where `main.tf` has Opus and Sonnet
5.6.

## Round 4: $30.72 so far

Round 4 is about how the game looks, and it is still running. As of 25
December 2026:

| Step | Cost |
|---|---:|
| Three agents each drew the same battle on a different model, and the player picked one. Sonnet's cost $2.36, Opus's $4.27 and Fable's $9.67, and the curator's a few cents | $16.35 |
| The picked look moved into the game: one pull request, about an hour | $14.37 |

Graphics cost more than rules: the agents open a lot of pictures, and pay for
each again at every later step.

## The limits here, and ours

The limits in `main.tf` are close to what we ran in rounds 1 to 3. In round 4
we raised them a long way, so that no agent would wait on one:

| Agent here | Dollars a day | Ours in rounds 1 to 3 | Ours in round 4 |
|---|---:|---:|---:|
| `captain` | $4 | $4 | $50 |
| `engine-coder` | $8 | $8 | $100 |
| `graphics-coder` | $8 | none yet | $100 |
| `art-director` | $4 | none yet | $50 |
| `reviewer` | $6 | $6 | $50 |
| `piece-coder-haiku` | $3 | $3 | $20 |
| `piece-coder-luna` | $3 | $3 | $20 |

**Do not start with round 4's.** Together they let the swarm spend hundreds of
dollars in a day.

What a limit does not do:

- **A day's limit is checked before a task starts.** A session that is running
  goes on past it, until its own tokens run out. So does one that an answer
  wakes, and several can start before any has spent much. In round 4, 10 million tokens
  on Opus came to about $4.50, and that is what one `engine-coder` session may
  use here.
- **It counts list price and run time,** so with Tex's 15% on top you are
  charged a little more than it says.
- **It is each agent's own.** The seven here add up to $36 a day, and that is
  not a ceiling, for the reasons above. The curator is outside it: its limit is
  2,500,000 tokens a day, about $1.50 at most at list price.
- **It can hold up good work.** Rounds 2 and 3 fell on one day, and two agents
  reached theirs. A person can press **Start now** on a waiting task.

**The one hard limit is the org's credit, with auto refill off.** At zero
nothing new starts, and what is running stops at its next call to a model, in
the middle of its work. That happened to us in round 1, and the swarm stood
still for almost three hours until someone added $5.
