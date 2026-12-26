# A swarm that builds a browser game

Seven agents that build a small browser game together, in rounds. You tell
the Captain what you want. It splits that into tasks, coders write the code,
an art director looks at the pictures, and a reviewer merges each change or
sends it back. Then the Captain releases it, you play it, and you say what to
change. A curator keeps what they learn, so the next round starts from it. It
runs on [Tex](https://trytex.ai), defined here as Terraform.

It is the swarm that builds [Fleets](https://github.com/try-tex-ai/fleets-claude),
made general so you can point it at a game of your own.
**[Play Fleets](https://try-tex-ai.github.io/fleets-claude/)** to see what it made.

> **It spends real money, and nobody approves the code.** How much depends
> mostly on the models you choose. The agents merge changes and publish the
> game without asking you. Read [docs/costs.md](docs/costs.md) and
> [docs/safety.md](docs/safety.md) first, and give it an org and a repository
> of its own.

## Who gives work to whom

```text
you → captain ─┬→ engine-coder ──────┐
               ├→ graphics-coder ────┤
               ├→ piece-coder-1 ─────┼→ art-director → back to the coder → reviewer → merged
               └→ piece-coder-2 ─────┘
```

| Agent | Default model | What it does |
|---|---|---|
| `captain` | Claude Opus 5.6 | Plans the round, gives out the work, releases the game. The only one you talk to |
| `engine-coder` | Claude Opus 5.6 | The rules, the computer's side, the tests, and how a new piece plugs in |
| `graphics-coder` | Claude Opus 5.6 | Finishes how one part looks |
| `piece-coder-1` | Claude Haiku 5.5 | One small piece that stands alone |
| `piece-coder-2` | GPT-6 Luna | The same job, so two can run on different models |
| `art-director` | Claude Opus 5.6 | Scores the pictures of a change, and passes it or sends it back |
| `reviewer` | Claude Sonnet 5.6 | Reads the change, runs the tests, then merges it or sends it back |

**The models are yours to choose.** One line in `terraform.tfvars` moves the
whole swarm to another, and one more moves a single agent:

```hcl
models = {
  all     = "openrouter/z-ai/glm-5.4"
  captain = "claude-opus-5-6"
}
```

Any Claude or GPT model works, and any on [OpenRouter](https://openrouter.ai/models)
that can use tools and see pictures, with your own OpenRouter key.
[docs/setup.md](docs/setup.md#4-the-models) has the details.

A change that leaves the picture alone skips the art director. A coder may ask
`engine-coder` for something its piece needs, once.

**It works in parallel.** The Captain cuts a big problem into small ones that
touch different files, and gives them out together: `engine-coder`,
`graphics-coder` and `art-director` each take three tasks at once, and each
piece-coder four. One big task holds up everything behind it, so this matters
most with a cheaper model, which can take many more steps to finish one.
`at_once` in `main.tf` sets the numbers.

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
4. The models, if you want others than the defaults.
5. `terraform apply`. Nothing runs until you write to `captain`.
6. The App's key, pasted into Tex.
7. A test, then "Build round 1 of BRIEF.md."

## What is here

```text
main.tf                      your swarm: the agents, their models and limits, who may message
                             whom, and the GitHub tool
variables.tf                 your repository, your GitHub App, the models, whom to email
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

**Each agent has a daily limit in dollars, set in `main.tf`.** It stops new work,
not a session that is already running. [docs/costs.md](docs/costs.md) says what
drives the cost and how to cap it.

## What it can build

Games that run in a browser, with no library and no build step. The checks and
the pictures rely on that. To build something else, start by changing
`game-repo/.github` and "How the code is laid out" in the brief.

The instructions in `agents/` are the ones we use for Fleets, with everything
about Fleets taken out. The originals are in [`fleets/shared/agents`](fleets/shared/agents).

## License

MIT
