# The swarm that builds Fleets

What we run to build [Fleets](https://github.com/try-tex-ai/fleets). We apply
it from this folder, so it is what the agents are told, not a copy of it.

**To run a swarm of your own, use [the folder above](..), not this one.** These
instructions are about our game, and its fourth round most of all. The limits
are far higher than you should start with ([docs/costs.md](../docs/costs.md)).

| Agent | In the folder above | Model | Takes work or messages from | At once | Dollars a day | Tokens a session | Steps a turn |
|---|---|---|---|---:|---:|---:|---:|
| `captain` | `captain` | Opus 5.6 | people, every coder, `art-director` | 1 | 50 | 50 million | 500 |
| `engine-coder` | `engine-coder` | Opus 5.6 | `captain`, the other coders, `art-director`, `reviewer` | 1 | 100 | 50 million | 600 |
| `graphics-coder` | `graphics-coder` | Opus 5.6 | `captain`, `engine-coder`, `art-director`, `reviewer` | 3 | 100 | 50 million | 600 |
| `art-director` | `art-director` | Opus 5.6 | `captain`, `engine-coder`, `graphics-coder` | 3 | 50 | 25 million | 300 |
| `reviewer` | `reviewer` | Sonnet 5.6 | every coder | 1 | 50 | 25 million | 300 |
| `ship-coder-haiku` | `piece-coder-haiku` | Haiku 5.5 | `captain`, `engine-coder`, `reviewer` | 4 | 20 | 25 million | 300 |
| `ship-coder-luna` | `piece-coder-luna` | GPT-6 Luna | `captain`, `engine-coder`, `reviewer` | 4 | 20 | 25 million | 300 |
| `reviewer-luna` | left out | GPT-6 Luna | `captain` | 2 | 20 | 25 million | 300 |

**The limits are far above what the work costs,** so that none holds it up. In
rounds 1 to 3 they were near the ones in [`../main.tf`](../main.tf), and the
Opus and Sonnet agents ran on version 5.5. `graphics-coder` and `art-director`
joined for round 4. `reviewer-luna` gave second opinions as a trial, and gets
no work now. Three more agents drew the look that round 4 builds, in a contest
between models. They were made in Tex by hand and are not here.

**In round 4 the agents watch the game move,** in a browser they fetch into
their sandbox, which is why `main.tf` lets some of them reach
`deb.debian.org`. The tool is
[`.github/eyes`](https://github.com/try-tex-ai/fleets/tree/25b5e49/.github/eyes)
in the game's repository. `../game-repo` leaves it out, as parts of it know
Fleets' own map, so the agents in the folder above judge still pictures.

`knowledge/` holds the knowledge base's first pages. The curator has changed
them since, in Tex, and an apply leaves its pages alone.

## Applying it

This works only for us, as it needs our org's token. The one setting not here
is whom Tex emails, in `terraform.tfvars`, which git ignores. The state is kept
outside the checkout:

```sh
terraform init -backend-config="path=$HOME/.config/tex/fleets.tfstate"
terraform plan
```

Read the plan before any apply: a change that is not in these files was made in
Tex by hand, and an apply would undo it. A change to the agents is a commit here
first, then an apply.
