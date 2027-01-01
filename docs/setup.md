# Setting it up

About an hour, most of it on GitHub. Nothing is spent before step 7.

## 1. A Tex org and its credit

1. Sign up at [app.trytex.ai](https://app.trytex.ai/?signup) and make an org.
   Use one that runs nothing else: the org's credit is the swarm's only hard
   limit, and at zero every agent in the org stops.
2. In **Settings, Billing**, check that auto refill is off, and top up what
   you are willing to lose. Start small: you can add more at any time, and the
   swarm goes on from where it stopped. [costs.md](costs.md) says what drives
   the cost.

The free plan runs 5 sessions at once and the Squadron plan 10. The swarm can ask
for 15, and what is over waits its turn.

Leave **Settings, Model keys** empty and Claude and GPT models run on Tex's
keys, paid from that credit. With a key of your own, that provider bills you, and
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

## 3. The agents' GitHub App

The agents act as an app you own, never as you. In your organization's
**Settings, Developer settings, GitHub Apps** (or your own account's), press
**New GitHub App**:

| Field | Value |
|---|---|
| GitHub App name | your choice, such as `Acme Game Swarm`. It shows on every pull request |
| Homepage URL | the repository's address |
| Webhook, Active | off |
| Where can this GitHub App be installed? | Only on this account |

Repository permissions, and nothing else:

| Permission | Access | For |
|---|---|---|
| Contents | Read and write | branches, merges, tags, moving `live` |
| Pull requests | Read and write | opening, commenting on and merging them |
| Actions | Read-only | finding and watching a run |
| Checks | Read-only | why a check failed |
| Commit statuses | Read-only | the same |
| Metadata | Read-only | GitHub requires it |

**Leave Workflows and Administration at No access.** The first keeps the
agents from changing the checks, and the second from changing the rules.

Create it, and note the **Client ID**. Under **Private keys**, press
**Generate a private key**, and a `.pem` file downloads. Then **Install App**,
your account, **Only select repositories**, the game's repository alone. The
page you land on ends in `/installations/<id>`: note that number too.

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

| Models | Written as | Whose key |
|---|---|---|
| Claude | `claude-opus-5-6` | Tex's, or your Anthropic key |
| GPT | `gpt-6-luna` | Tex's, or your OpenAI key |
| Any on [OpenRouter](https://openrouter.ai/models) | `openrouter/<maker>/<model>` | your own OpenRouter key |

- **OpenRouter needs your own key.** Make one at OpenRouter with a credit limit on it,
  and save it in Tex under **Settings, Model keys** before you apply.
- **Pick a model that uses tools and takes pictures as input.** Every
  agent uses tools and looks at pictures of the game. OpenRouter's page for a
  model says what it takes.
- **Some models may keep your data.** Tex refuses those until an admin allows them, on
  the same page.
- **The curator stays on its own model.** `all` does not change it, and it takes
  only a Claude or GPT model: `curator = "gpt-6-luna"`. So a swarm on OpenRouter
  still uses a little of Tex's credit for it, and for the minutes agents run.

Tex runs Claude on Claude Code and every other model on Codex. The instructions work on
both.

**To switch later,** change `models` and `terraform apply`. Do it between rounds: a session
that began on Claude cannot go on with another maker's model, or the other way
round.

## 5. The agents

In Tex, open **Settings, API tokens** and make a token. Then, in this folder:

```sh
cp terraform.tfvars.example terraform.tfvars   # and fill it in
read -rs TEX_API_KEY && export TEX_API_KEY     # paste the token, press Enter
terraform init
terraform plan
```

The plan should read `13 to add`: the GitHub tool, the knowledge base, what
lets the agents use each, seven agents and two policies. Tex refuses an agent,
tool or knowledge base whose name your org already uses. The plan also warns
that the project General does not have the knowledge base yet: the same apply
gives it. Then:

```sh
terraform apply
```

Nothing runs yet. Keep `terraform.tfstate`: it is what lets a later apply
change or remove these agents. After you pull a newer copy of this repository,
run `terraform init` again before the next apply.

## 6. The App's key

In Tex, open **Tools, game-github**. Paste the whole `.pem` file under
**Private key** and save. Then delete the download: a lost key is replaced by
generating another. Tex keeps the key in your org's vault, and no agent's
sandbox ever holds it.

## 7. A test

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
your app's name with `[bot]` after it.

## 8. Round 1

Start a new session with `captain`:

> Build round 1 of BRIEF.md.

It answers with a plan, then works. When it is done it tells you what to try
and where. Play it, then start another new session with `captain` and say what
you think. That is the next round.

**Use a new session for each round.** One session can give out 20 tasks in its
life, and more turns or tokens do not add to that. Nothing is lost: the Captain
reads its notes in `swarm/` and the knowledge base first.

**World** in Tex shows the agents at work, and **Stats** what each has cost.

## When something stops

Each agent's page lists what waits and why.

| What you see | What to do |
|---|---|
| A task waits on the agent's day | It has reached its `dollars` in `main.tf`. Press **Start now**, raise it and apply, or wait |
| A session needs you: it ran out of steps or tokens | A coder's is reported to the Captain, which gives the work out again. The Captain's own is yours: give it more in its session |
| The Captain says it can add no more tasks | It has used its 20. Start a new session: "Round 2 stopped partway. See what is merged and open on GitHub, and finish it." |
| Everything stopped | The org's credit is gone. Add some, then write to `captain`: "Go on." |
| A change was sent back three times | The coder stops, and the Captain rewrites the task, moves it or drops it |

## To stop everything

**Stopping one session can wake another,** because the agent that gave the work
is told how it ended. So, in this order:

1. On GitHub, suspend the app's installation, so nothing more is merged or
   released.
2. In Tex, on every agent's page, **Pause the queue**, so no new task starts.
3. Stop each session that is running.
4. Look again a minute later, and stop whatever woke.

`terraform destroy` removes the agents, the tool and the knowledge base with
all it learned. The repository, the app and the game stay.
