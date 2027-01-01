# The swarm that builds Fleets: its agents, what each is told, and their limits.
# Each folder beside this one is one build of the game by it, in a project of its
# own in Tex.

terraform {
  required_version = ">= 1.11"
  required_providers {
    tex = {
      source  = "try-tex-ai/tex"
      version = "~> 0.10"
    }
  }
}

variable "build" {
  description = "What this build is called, such as deepseek. Its project, in Tex, and its repository are then fleets-deepseek. Every build's agents have the same names, each in its own project."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,15}$", var.build))
    error_message = "build is one short word of small letters and digits, such as deepseek."
  }
}

variable "models" {
  description = "Models to use in place of the ones below: `all` for every agent, an agent's name, for that one alone, which wins over `all`, and `curator` for the knowledge base's curator, which `all` leaves as it is."
  type        = map(string)
  default     = {}
}

variable "look" {
  description = "The look picked for round 4: its name on its branch, look/NAME, and the commit. Null for a build whose BRIEF.md names what its graphics round starts from: its agents are then told to follow that."
  type        = object({ name = string, commit = string })
  default     = { name = "look-opus", commit = "b8357a36" }
}

variable "most_dollars_a_day" {
  description = "The most any one agent's sessions may cost in 24 hours before its next task waits, when that is less than its own limit below."
  type        = number
  default     = 1000
}

variable "least_tokens_per_session" {
  description = "Gives every agent at least this many tokens a session, where its own limit below is lower. Money is then what stops a build: `go BUILD watch`."
  type        = number
  default     = 0
}

variable "tokens_per_session" {
  description = "An agent's limit on tokens a session, in place of what its own limit below and least_tokens_per_session give it."
  type        = map(number)
  default     = {}
}

variable "at_once" {
  description = "How many tasks an agent works on at the same time, in place of its own number below."
  type        = map(number)
  default     = {}
}

variable "notify_email" {
  description = "Members of the Tex org emailed when an agent fails or a limit stops it."
  type        = list(string)
}

locals {
  # A build's project and its repository have one name.
  project = "fleets-${var.build}"
  repo    = "try-tex-ai/${local.project}"

  # What watches the game move (.github/eyes in its repository) fetches a
  # browser from Debian, whose packages apt checks the signatures of.
  eyes = ["deb.debian.org"]

  # The limits are far above what the work costs, so that none holds it up: they
  # stop an agent that goes in circles. The org's credit holds the total.
  agents = {
    captain = {
      file    = "captain.md"
      model   = "claude-opus-5-6"
      senders = ["member", "agent:engine-coder", "agent:ship-coder-haiku", "agent:ship-coder-luna", "agent:graphics-coder", "agent:art-director"]
      at_once = 1
      dollars = 50
      tokens  = 50000000
      turns   = 500
      egress  = local.eyes
    }
    engine-coder = {
      file    = "engine-coder.md"
      model   = "claude-opus-5-6"
      senders = ["agent:captain", "agent:ship-coder-haiku", "agent:ship-coder-luna", "agent:reviewer", "agent:graphics-coder", "agent:art-director"]
      at_once = 3
      dollars = 100
      tokens  = 50000000
      turns   = 600
      egress  = local.eyes
    }
    ship-coder-haiku = {
      file    = "ship-coder.md"
      model   = "claude-haiku-5-5"
      senders = ["agent:captain", "agent:engine-coder", "agent:reviewer"]
      at_once = 4
      dollars = 20
      tokens  = 25000000
      turns   = 300
    }
    ship-coder-luna = {
      file    = "ship-coder.md"
      model   = "gpt-6-luna"
      senders = ["agent:captain", "agent:engine-coder", "agent:reviewer"]
      at_once = 4
      dollars = 20
      tokens  = 25000000
      turns   = 300
    }
    graphics-coder = {
      file    = "graphics-coder.md"
      model   = "claude-opus-5-6"
      senders = ["agent:captain", "agent:engine-coder", "agent:art-director", "agent:reviewer"]
      at_once = 3
      dollars = 100
      tokens  = 50000000
      turns   = 600
      egress  = local.eyes
    }
    # It merges nothing, so it can look at several changes at once.
    art-director = {
      file       = "art-director.md"
      model      = "claude-opus-5-6"
      senders    = ["agent:captain", "agent:engine-coder", "agent:graphics-coder"]
      at_once    = 3
      dollars    = 50
      tokens     = 25000000
      turns      = 300
      gives_work = false
      egress     = local.eyes
    }
    # New reviews start one at a time. A fix goes back at once to the session
    # that read it first, past at_once, so two reviews can overlap. GitHub
    # keeps that safe: it refuses to merge a branch that is behind main.
    reviewer = {
      file       = "reviewer.md"
      model      = "claude-sonnet-5-6"
      senders    = ["agent:engine-coder", "agent:ship-coder-haiku", "agent:ship-coder-luna", "agent:graphics-coder"]
      at_once    = 1
      dollars    = 50
      tokens     = 25000000
      turns      = 300
      gives_work = false
      egress     = local.eyes
    }
    # A second reviewer, from the early rounds. It gets no work: the Captain's
    # instructions do not name it, nor does the Captain hear from it.
    reviewer-luna = {
      file       = "reviewer-luna.md"
      model      = "gpt-6-luna"
      senders    = ["agent:captain"]
      at_once    = 2
      dollars    = 20
      tokens     = 25000000
      turns      = 300
      gives_work = false
    }
  }
}

module "swarm" {
  source = "../../swarm"

  folder    = path.module
  knowledge = "${path.root}/knowledge"
  project   = local.project
  game      = "Fleets"
  repo      = local.repo
  url       = "https://try-tex-ai.github.io/${local.project}/"
  agents = { for name, a in local.agents : name => merge(a, {
    dollars = min(a.dollars, var.most_dollars_a_day)
    tokens  = lookup(var.tokens_per_session, name, max(a.tokens, var.least_tokens_per_session))
    at_once = lookup(var.at_once, name, a.at_once)
  }) }
  models       = var.models
  words        = { look = var.look, build = var.build }
  notify_email = var.notify_email

  also = var.build == "claude" ? "" : <<-EOT

    ## This is a second build

    Another game called Fleets already exists, in another repository. Never look
    for it, open it or read anything about it. If any agent does, the whole round is
    thrown away.
    Work only in ${local.repo}, from its BRIEF.md.

    ## Push early and often

    You can be stopped at any moment, and what is not pushed is then lost. So if
    you write code, commit and push to your branch as soon as anything works, and
    open a draft pull request then. Push again after each piece that works, and
    before anything long. A push to a draft may still fail `npm test`. When it
    passes and you are done, run `gh pr ready <number>`, then ask for the review.
    When you take up work again, look first for your branch on GitHub.
  EOT

  knowledge_base = {
    name           = var.build == "claude" ? "fleets" : local.project # the first build's is older than its project
    description    = "What the agents that build Fleets, a small browser game, have learned across rounds: what the player wants, what makes a match fair, how the game is built, and the mistakes reviews caught."
    tokens_per_day = 10000000
  }
}
