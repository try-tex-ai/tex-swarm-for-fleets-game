# What drives the cost, and how to cap it

**This spends real money, and it can go fast,** since several agents work at
once and none of them asks before spending. How much a round costs depends mostly on
the models you choose, then on how much you ask for.

## What drives it

- **The models.** Prices per token differ many times over from one model to the
  next. `captain`, `engine-coder` and `graphics-coder` do the longest work, so
  theirs matter most. A cheaper model that takes more tries, or gets more sent
  back, saves less than its price suggests.
- **Long sessions.** At every step an agent sends its model the conversation so
  far. Providers charge less for what they have cached, and how much less varies.
- **Pictures.** Each one an agent opens is sent again at every later step, so work
  on the graphics uses more than work on the rules.
- **Work sent back.** Each review and each fix is more steps for two agents.
- **What you ask for.** A round with ten pieces costs more than one with three. A clear
  `BRIEF.md` saves rounds.

You pay for the models and for the minutes the agents run.
[Tex's pricing](https://trytex.ai/#pricing) has the rates on Tex credit, and **Stats**
in Tex shows what each agent has spent.

## How to cap it

**The org's credit, with auto refill off, is the one hard stop.** At zero nothing new
starts, and what is running stops at its next call to a model, in the middle of
its work. Add credit and tell `captain` "Go on." to continue.

**It does not cap a model on your own key.** With your OpenRouter, Anthropic or
OpenAI key, that provider bills you for the model, and Tex's credit pays only for
the minutes. Set a limit with the provider: on OpenRouter, a credit limit on the
key itself.

The limits in `main.tf` slow things down before that. For each agent:

| Setting | What it stops |
|---|---|
| `dollars` | New tasks, once its sessions of the last 24 hours have cost this much |
| `tokens` | One session, once it has used this many, cached ones included |
| `at_once` | How many tasks it works on at the same time. More finishes sooner, and spends sooner too |

What they do not do:

- **`dollars` does not stop a session that is running.** It is checked before a task
  starts, so a session goes on past it until its own `tokens` run out. So does
  one that an answer wakes, and several can start before any has spent much.
- **They do not add up to a ceiling,** for the same reason. The curator is outside
  them too: it has a limit of its own, in tokens a day.
- **`tokens` is not an amount of money.** The same number costs many times more on
  one model than on another. If you move an agent to a dearer model, lower it. A
  cheaper one can use many times the tokens for the same work: raise it, or
  sessions stop halfway.
- **They can hold up good work.** When an agent has reached its day, press **Start
  now** on the waiting task, or raise `dollars` and apply.

Start with little credit and one round, look at **Stats**, then decide what the next
round may spend.
