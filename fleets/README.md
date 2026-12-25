# The swarm that builds Fleets

The setup we run to build [Fleets](https://github.com/try-tex-ai/fleets): the
agents, exactly what each one is told, and their limits.

**To run a swarm of your own, use [the folder above](..), not this one.** These
instructions are about our game, and its fourth round most of all. The limits in
`main.tf` are set high so that none holds up the work, and they let the swarm
spend a great deal in a day: do not start with them
([docs/costs.md](../docs/costs.md)).

| Agent | In the folder above | Takes work or messages from |
|---|---|---|
| `captain` | `captain` | people, every coder, `art-director` |
| `engine-coder` | `engine-coder` | `captain`, the other coders, `art-director`, `reviewer` |
| `graphics-coder` | `graphics-coder` | `captain`, `engine-coder`, `art-director`, `reviewer` |
| `art-director` | `art-director` | `captain`, `engine-coder`, `graphics-coder` |
| `reviewer` | `reviewer` | every coder |
| `ship-coder-haiku` | `piece-coder-1` | `captain`, `engine-coder`, `reviewer` |
| `ship-coder-luna` | `piece-coder-2` | `captain`, `engine-coder`, `reviewer` |
| `reviewer-luna` | left out | `captain` |

`main.tf` has each one's model and limits, and `models` in `terraform.tfvars`
changes a model, as in the folder above. The two ship coders are named after the
models they started on. `reviewer-luna` gave second opinions in the early rounds, and
gets no work now.

**The agents watch the game move,** in a browser they fetch into
their sandbox, which is why `main.tf` lets some of them reach
`deb.debian.org`. The tool is
[`.github/eyes`](https://github.com/try-tex-ai/fleets/tree/25b5e49/.github/eyes)
in the game's repository. `../game-repo` leaves it out, as parts of it know
Fleets' own map, so the agents in the folder above judge still pictures.

`knowledge/` holds the knowledge base's first pages. The curator keeps them up to
date in Tex, and an apply leaves its pages alone.

## Applying it

This works only for us, as it needs our org's token. Whom Tex emails is in
`terraform.tfvars`, which git ignores. The state is kept
outside the checkout:

```sh
terraform init -backend-config="path=$HOME/.config/tex/fleets.tfstate"
terraform plan
```

Read the plan before any apply: a change that is not in these files was made in
Tex by hand, and an apply would undo it. A change to the agents is a commit here
first, then an apply.
