# The swarm that builds Fleets

The setup we run to build [Fleets](https://github.com/try-tex-ai/fleets-claude): the
agents, exactly what each one is told, and their limits.

**To run a swarm of your own, use [the folder above](..), not this one.** These
instructions are about our game, and its fourth round most of all. The limits in
`shared/main.tf` are set high so that none holds up the work, and they let the swarm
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

`shared/main.tf` has each one's model and limits, and `models` in `terraform.tfvars`
changes a model, as in the folder above. The two ship coders are named after the
models they started on. `reviewer-luna` gave second opinions in the early rounds, and
gets no work now.

**The agents watch the game move,** in a browser they fetch into
their sandbox, which is why `shared/main.tf` lets some of them reach
`deb.debian.org`. The tool is
[`.github/eyes`](https://github.com/try-tex-ai/fleets-claude/tree/25b5e49/.github/eyes)
in the game's repository. `../game-repo` leaves it out, as parts of it know
Fleets' own map, so the agents in the folder above judge still pictures.

Each build's `knowledge/` holds the knowledge base's first pages. The curator keeps them up to
date in Tex, and an apply leaves its pages alone.

## A folder for each build

`shared/` is the swarm: the agents, their instructions and their limits, once.
Each folder beside it is one build of the game by that swarm, and says only what
differs. `claude/` is the first build. `deepseek/` is the second.

Each build is alone in a project in Tex, with its own repository, knowledge base and
Captain. So every build's agents have the same names, and none can give work to
another build's.

| Setting | What it does |
|---|---|
| `build` | goes after `fleets-` in the name of the build's project in Tex and of its repository, such as `fleets-deepseek`. Its knowledge base has that name too, but the first build's, which is `fleets` |
| `models` | what the agents run on |
| `look` | the look picked for round 4. Until then it is `null`, and the instructions leave round 4 out |
| `most_dollars_a_day` | the most any one agent may spend in a day |
| `least_tokens_per_session` | raises every agent's limit on tokens to this, so that money stops a build and tokens do not |
| `tokens_per_session` | the same limit for one agent, by name |
| `at_once` | how many tasks one agent works on at the same time. `engine-coder` does three, and did one in the first build |

Its `knowledge/` holds blank first pages. For another build, copy `deepseek/`,
name the folder after the build, and change `build` and `models`. Before
the first apply, in Tex, give the org its repository in Org settings, GitHub, with **Read and
write**, untick it in the project General, and make the build's project.

## Applying it

This works only for us, as it needs our org's token, which `go` asks for and
keeps nowhere. Whom Tex emails is in each folder's `terraform.tfvars`, which git
ignores. Each build's state is in `~/.config/tex`, outside the checkout.

```sh
./go deepseek apply              # shows the change, asks, and applies it
./go deepseek watch round-1 11   # stops this build once round-1 has cost $11
./go deepseek stop               # stops this build now
./go deepseek peeked             # which sessions name the first game
```

Open `watch` before the first message of a round: it counts from when it first
opens. It reads what Tex charged and what OpenRouter billed every 20 seconds, and
needs the laptop awake. It touches no other build's agents.

Read the plan before any apply: a change that is not in these files was made in
Tex by hand, and an apply would undo it. A change to `shared/` changes every build
at its next apply.

**One build's folder with another's state** would delete that build's agents. `go`
refuses it, and so does Terraform itself, for a destroy too. It refuses a state from
before each build had a project as well, whose agents are in General. Nothing that
exists is taken over: Terraform refuses to make an agent whose name is taken in its
project, or a knowledge base whose name is taken in the org.
