# The swarm that builds Fleets, as it runs. README.md says how it differs from
# the one in the folder above.

terraform {
  required_version = ">= 1.11"
  required_providers {
    tex = {
      source  = "try-tex-ai/tex"
      version = "~> 0.7.0"
    }
  }
  # We name the state's place at init, outside this checkout.
  backend "local" {}
}

provider "tex" {
  url = "https://app.trytex.ai"
  # api_key comes from TEX_API_KEY: an admin's API token, from Settings.
}

variable "notify_email" {
  description = "Members of the Tex org emailed when an agent fails or a limit stops it."
  type        = list(string)
}

variable "models" {
  description = "Models to use in place of the ones in main.tf: `all` for every agent, an agent's name for that one alone, which wins over `all`, and `curator` for the knowledge base's curator, which `all` leaves as it is."
  type        = map(string)
  default     = {}
}

locals {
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
      at_once = 1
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
  source = "../swarm"

  folder       = path.module
  game         = "Fleets"
  repo         = "try-tex-ai/fleets"
  url          = "https://try-tex-ai.github.io/fleets/"
  agents       = local.agents
  models       = var.models
  notify_email = var.notify_email

  # Made on the Tools page, before Terraform could make one on a GitHub App.
  github_tool = "fleets-github"

  knowledge_base = {
    name           = "fleets"
    description    = "What the agents that build Fleets, a small browser game, have learned across rounds: what the player wants, what makes a match fair, how the game is built, and the mistakes reviews caught."
    tokens_per_day = 10000000
  }
}
