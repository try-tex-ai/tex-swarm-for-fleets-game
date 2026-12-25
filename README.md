# A swarm that builds a browser game

Seven agents that build a small browser game together, in rounds. You tell
the Captain what you want. It splits that into tasks, coders write the code,
an art director looks at the pictures, and a reviewer merges each change or
sends it back. Then the Captain releases it, you play it, and you say what to
change. A curator keeps what they learn, so the next round starts from it. It
runs on [Tex](https://trytex.ai), defined here as Terraform.

It is the swarm that builds [Fleets](https://github.com/try-tex-ai/fleets),
made general so you can point it at a game of your own.
**[Play Fleets](https://try-tex-ai.github.io/fleets/)** to see what it made.

> **It spends real money, and nobody approves the code.** Our first three
> rounds cost $31.15. The agents merge changes and publish the game without
> asking you. Read [docs/costs.md](docs/costs.md) and
> [docs/safety.md](docs/safety.md) first, and give it an org and a repository
> of its own.

## Who gives work to whom

```text
you → captain ─┬→ engine-coder ──────┐
               ├→ graphics-coder ────┤
               ├→ piece-coder-haiku ─┼→ art-director → back to the coder → reviewer → merged
               └→ piece-coder-luna ──┘
```

| Agent | Model | What it does |
|---|---|---|
| `captain` | Claude Opus 5.6 | Plans the round, gives out the work, releases the game. The only one you talk to |
| `engine-coder` | Claude Opus 5.6 | The rules, the computer's side, the tests, and how a new piece plugs in |
| `graphics-coder` | Claude Opus 5.6 | Finishes how one part looks |
| `piece-coder-haiku` | Claude Haiku 5.5 | One small piece that stands alone |
| `piece-coder-luna` | GPT-6 Luna | The same, on another cheap model |
| `art-director` | Claude Opus 5.6 | Scores the pictures of a change, and passes it or sends it back |
| `reviewer` | Claude Sonnet 5.6 | Reads the change, runs the tests, then merges it or sends it back |

A change that leaves the picture alone skips the art director. A coder may ask
`engine-coder` for something its piece needs, once.

Each arrow is one call to Tex's `add_tasks` with `report: true`: when the work
ends, Tex wakes the session that gave it, with the other's last message. So a
fix goes back to the session that asked for it, and no agent sits and waits.

## Set it up

You need a Tex org with credit, a GitHub account, and
[Terraform](https://developer.hashicorp.com/terraform/install) 1.11 or later.
[docs/setup.md](docs/setup.md) goes through it, in about an hour:

1. A Tex org of its own, with auto refill off and the credit you are willing
   to spend.
2. A repository for your game, started from [`game-repo/`](game-repo), with
   your game written into its `BRIEF.md`.
3. A GitHub App for the agents to act as.
4. `terraform apply`. Nothing runs until you write to `captain`.
5. The App's key, pasted into Tex.
6. A test, then "Build round 1 of BRIEF.md."

## What is here

```text
main.tf                      your swarm: the agents, their models and limits, who may message
                             whom, and the GitHub tool
variables.tf                 your repository, your GitHub App, whom to email
agents/                      each agent's instructions
knowledge-base-guidance.md   what the curator keeps
knowledge/                   the knowledge base's first pages, with what Fleets taught us
game-repo/                   what your game's repository starts with: the brief to fill in,
                             the checks, the pictures and the release
docs/                        setup, costs, safety
swarm/                       the Terraform module that makes a swarm from all that
fleets/                      the swarm that builds Fleets, on the same module. We apply it
                             from here
```

The agents read the knowledge base at `/knowledge_base` and never write it:
the curator does, from what each session reports. The first pages are a seed.
Once the curator or a person changes one, a later `terraform apply` leaves it
as it is.

**The limits here are lower than ours.** Each agent stops taking new work
after $3 to $8 a day, where we now let some spend $100.
[docs/costs.md](docs/costs.md) says why, and what a limit does not stop.

## What we have and have not run

The agents in [`fleets/`](fleets) have worked with real models for four rounds,
and the last is not over. The instructions in `agents/` are theirs with Fleets
taken out: ships became pieces, and what was only about one round is gone. Both
swarms are made by the same Terraform, in `swarm/`. We have applied this configuration to a test copy of Tex and played
rounds on it with scripts in place of the models and of GitHub. The tasks,
reports, limits and refusals worked. **No model has built a game from it
yet.**

They build a game that runs in a browser with no library and no build step,
because the checks and the pictures rely on that. For anything else, start
with `game-repo/.github` and "How the code is laid out" in the brief.

## License

MIT
