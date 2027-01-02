# Setting it up

Under an hour, most of it on GitHub. Nothing is spent before step 6.

## 1. A Tex org and its credit

1. Sign up at [app.trytex.ai](https://app.trytex.ai/?signup) and make an org.
   Use one that runs nothing else: the org's credit is the swarm's only hard
   limit, and at zero every agent in the org stops.
2. In **Org settings, Billing**, check that auto refill is off, and top up what
   you are willing to lose. Start small: you can add more at any time, and the
   swarm goes on from where it stopped. [costs.md](costs.md) says what drives
   the cost.

With no plan, Tex runs 5 agents at once, and on Squadron 10. The swarm can ask
for 15, and what is over waits its turn.

Leave **Org settings, Model keys** empty and every model is paid
with that credit. With a key of your own, that provider bills you, and
**the org's credit no longer caps what you spend on its models**. Set a limit
with the provider first.

## 2. The game's repository

You need git, and `gh` signed in to GitHub with leave to push workflows (`gh
auth refresh -s workflow`). Use a public repository, unless your GitHub plan
has rulesets and Pages for private ones. On a private one, the comment with a
pull request's pictures shows none; the agents still see them.

1. Copy the starter, and write your game into `BRIEF.md`. It is worth an
   evening: it is what everything else follows. Ours, as round 1 started, is
   [here](https://github.com/try-tex-ai/fleets-claude/blob/e3871c9/BRIEF.md).

   ```sh
   cp -r game-repo ../my-game
   cd ../my-game
   # edit BRIEF.md and README.md, and add a LICENSE if you want one
   git init -b main
   git add -A
   git commit -m "The brief and the checks"
   gh repo create acme/my-game --public --source . --push
   ```

2. On GitHub, in the repository's **Settings**:

   - **Actions, General.** Allow your own actions, and select others: tick
     **Allow actions created by GitHub**. Under approval for fork pull
     requests, **Require approval for all external contributors**. Under
     Workflow permissions, **Read repository contents and packages
     permissions**, with **Allow GitHub Actions to create and approve pull
     requests** unticked. Save each.
   - **Pages.** Source: **GitHub Actions**.
   - **Environments, github-pages.** Make it if it is not listed. Under
     deployment branches, **Selected branches and tags**, add `live`, and remove the rule for `main`. Without
     this, every release is refused.
   - **Rules, Rulesets.** **New ruleset, Import a ruleset**, and pick
     `.github/rulesets/main.json` from your copy. The same again with
     `live.json`.

From here on, `main` takes only pull requests whose checks passed, from you
too. That is how you change `BRIEF.md` or the checks later. Do not press
**Approve and run** on a stranger's pull request before you have read it.

## 3. GitHub, and a project, in Tex

The agents act on GitHub as Tex's app, never as you. There is no key to make or
paste. In Tex, as an admin of your org:

1. In **Org settings, GitHub**, press the button that connects GitHub to your org
   and sign in as an owner of the account that has the game. Install the app
   there on **Only select repositories**: the game's alone.
2. Back in Tex, tick the game's repository, pick **Read and write**, and save.
   Is it missing? Press **Refresh the list**.
3. Press **New project** and name it, such as `my-game`. The swarm is to be alone in
   it. Choose who has it: they can write to the Captain and change the agents, so
   only people you would let merge and release.
4. Tex gives a repository ticked in Settings to the project General too. In
   **General, Settings, GitHub repositories**, untick the game and press **Save
   repositories**, so that no agent outside the swarm reaches it.
5. Open **Tools**, then `github`. Under **Who may use github**, press **Change who
   may use it** and tick a role that your project has, such as `member`.

The app reads and writes code, pull requests and issues, and reads how the checks
went. It has no access to workflows or administration, so no agent can change the
checks or the rules.

## 4. The models

Skip this to use the defaults, which are in `main.tf`. To change them, set `models`
in `terraform.tfvars` once step 5 has you make it:

```hcl
models = { all = "openrouter/z-ai/glm-5.4" }
```

That is the whole swarm on one model. Or name agents, and a name wins over `all`:

```hcl
models = {
  all           = "openrouter/minimax/minimax-m4"
  captain       = "claude-opus-5-6"
  piece-coder-1 = "gpt-6-luna"
}
```

| Models | Written as | How you pay |
|---|---|---|
| Claude | `claude-opus-5-6` | Tex credit, or your Anthropic key |
| GPT | `gpt-6-luna` | Tex credit, or your OpenAI key |
| Any on [OpenRouter](https://openrouter.ai/models) | `openrouter/<maker>/<model>` | Tex credit, or your own OpenRouter key |

- **OpenRouter's models run on Tex credit or your own key.** For your own, make one at
  OpenRouter with a credit limit on it, and save it in Tex under **Org settings, Model keys** before you apply.
- **Pick a model that uses tools and takes pictures as input.** Every
  agent uses tools and looks at pictures of the game. OpenRouter's page for a
  model says what it takes.
- **Some models may keep your data.** Tex refuses those until an admin allows them, on
  the same page.
- **The curator stays on its own model.** `all` does not change it. Name it
  to change it: `curator = "gpt-6-luna"`.
- **Minutes are always on Tex credit.** With your own key, the minutes agents run still
  use a little of it.

Tex runs Claude on Claude Code, GPT on Codex and every other model on Pi. The
instructions were written for Claude Code and Codex.

**To switch later,** change `models` and `terraform apply`. Do it between rounds: a session
that began on Claude cannot go on with another maker's model, or the other way
round.

## 5. The agents

In Tex, open **Org settings, API tokens** and make a token. Then, in this folder:

```sh
cp terraform.tfvars.example terraform.tfvars   # and fill it in
read -rs TEX_API_KEY && export TEX_API_KEY     # paste the token, press Enter
terraform init
terraform plan
```

The plan should read `13 to add`: the knowledge base, what gives your project it,
the GitHub tool and the repository, seven agents and two policies. Tex refuses a
knowledge base whose name your org already uses. The plan also warns that the
project lacks things the agents use: the same apply gives them. Then:

```sh
terraform apply
```

Nothing runs yet. Keep `terraform.tfstate`: it is what lets a later apply
change or remove these agents. After you pull a newer copy of this repository,
run `terraform init` again before the next apply.

An agent stays in the project it was made in. So a swarm made before this repository
had the setting `project`, whose agents are in General, stays on the copy that made it.

## 6. A test

This uses a little credit, and shows whether GitHub is set up right. Open
`captain` in Tex and send:

> Before round 1, test the setup. Give out no work. In one pull request, add
> `swarm/NOTES.md` with one line saying the swarm is set up. Wait for its
> checks, run `.github/look.sh` on it, run `gh pr update-branch` on it, and
> merge it. Then, on a new branch, try to push a changed comment in
> `.github/workflows/check.yml`. This once, I am asking you to: GitHub should
> refuse it. Release nothing. Tell me how each step went, with GitHub's own
> words for the refusal.

GitHub refusing the last step is the right answer. If the agent refused it
instead, the test says nothing: ask again. There are no pictures yet,
and that is right too. On GitHub, the pull request and its merge should show
`tex-agents[bot]`.

## 7. Round 1

Start a new session with `captain`:

> Build round 1 of BRIEF.md.

It answers with a plan, then works. When it is done it tells you what to try
and where. Play it, then start another new session with `captain` and say what
you think. That is the next round.

**Use a new session for each round.** The Captain gives out at most 20 tasks
in a session, and more turns or tokens do not add to that. Nothing is lost: the Captain
reads its notes in `swarm/` and the knowledge base first.

**World** in Tex shows the agents at work, and **Stats** what each has cost.

## When something stops

Each agent's page lists what waits and why.

| What you see | What to do |
|---|---|
| A task waits on the agent's day | It has reached its `dollars` in `main.tf`. Press **Start now**, raise it and apply, or wait |
| A session needs you: it ran out of steps or tokens | A coder's is reported to the Captain, which gives the work out again. The Captain's own is yours: give it more in its session |
| The Captain says it can add no more tasks | It has given out its 20. Start a new session: "Round 2 stopped partway. See what is merged and open on GitHub, and finish it." |
| Everything stopped | The org's credit is gone. Add some, then write to `captain`: "Go on." |
| A change was sent back three times | The coder stops, and the Captain rewrites the task, moves it or drops it |

## To stop everything

**Stopping one session can wake another,** because the agent that gave the work
is told how it ended. So, in this order:

1. In your project's **Settings, GitHub repositories**, untick the game and save,
   so nothing more is merged or released.
2. In Tex, on every agent's page, **Pause the queue**, so no new task starts.
3. Stop each session that is running.
4. Look again a minute later, and stop whatever woke.

`terraform destroy` removes the agents and the knowledge base with all it
learned. The project, the repository and the game stay.
