locals {
  owner     = lower(split("/", var.repo)[0])
  repo_name = split("/", var.repo)[1]
  url       = coalesce(var.url, "https://${local.owner}.github.io/${local.repo_name}/")

  # The agents. swarm/variables.tf says what each setting does. To change a
  # model, set `models` in terraform.tfvars instead of editing this. Only the Captain listens to
  # people, so there is one place to talk. The coders each take several tasks at
  # once: the Captain cuts the work so that they never share a file.
  agents = {
    captain = {
      file    = "captain.md"
      model   = "claude-opus-5-6"
      senders = ["member", "agent:engine-coder", "agent:graphics-coder", "agent:art-director", "agent:piece-coder-1", "agent:piece-coder-2"]
      at_once = 1
      dollars = 4
      tokens  = 5000000
      turns   = 80
    }
    engine-coder = {
      file    = "engine-coder.md"
      model   = "claude-opus-5-6"
      senders = ["agent:captain", "agent:graphics-coder", "agent:piece-coder-1", "agent:piece-coder-2", "agent:art-director", "agent:reviewer"]
      at_once = 3
      dollars = 8
      tokens  = 10000000
      turns   = 150
    }
    graphics-coder = {
      file    = "graphics-coder.md"
      model   = "claude-opus-5-6"
      senders = ["agent:captain", "agent:engine-coder", "agent:art-director", "agent:reviewer"]
      at_once = 3
      dollars = 8
      tokens  = 10000000
      turns   = 150
    }
    piece-coder-1 = {
      file    = "piece-coder.md"
      model   = "claude-haiku-5-5"
      senders = ["agent:captain", "agent:engine-coder", "agent:art-director", "agent:reviewer"]
      at_once = 4
      dollars = 3
      tokens  = 10000000
      turns   = 100
    }
    piece-coder-2 = {
      file    = "piece-coder.md"
      model   = "gpt-6-luna"
      senders = ["agent:captain", "agent:engine-coder", "agent:art-director", "agent:reviewer"]
      at_once = 4
      dollars = 3
      tokens  = 10000000
      turns   = 100
    }
    # It merges nothing, so it can look at several changes at once.
    art-director = {
      file       = "art-director.md"
      model      = "claude-opus-5-6"
      senders    = ["agent:captain", "agent:engine-coder", "agent:graphics-coder", "agent:piece-coder-1", "agent:piece-coder-2"]
      at_once    = 3
      dollars    = 4
      tokens     = 4000000
      turns      = 60
      gives_work = false
    }
    # New reviews start one at a time. A fix goes back at once to the session
    # that read it first, past at_once, so two reviews can overlap. GitHub
    # keeps that safe: it refuses to merge a branch that is behind main.
    reviewer = {
      file       = "reviewer.md"
      model      = "claude-sonnet-5-6"
      senders    = ["agent:engine-coder", "agent:graphics-coder", "agent:piece-coder-1", "agent:piece-coder-2"]
      at_once    = 1
      dollars    = 6
      tokens     = 4000000
      turns      = 60
      gives_work = false
    }
  }
}

module "swarm" {
  source = "./swarm"

  folder       = path.module
  project      = var.project
  game         = var.game
  repo         = var.repo
  url          = local.url
  agents       = local.agents
  models       = var.models
  notify_email = var.notify_email

  knowledge_base = {
    name           = "game"
    description    = "What the agents that build ${var.game}, a small browser game, have learned across rounds: what the player wants, what makes it fair and fun, how it is built, and the mistakes reviews caught."
    tokens_per_day = 2500000
  }
}

output "captain" {
  description = "The agent to talk to. The others take work only from agents."
  value       = "captain"
  depends_on  = [module.swarm]
}

output "plays_at" {
  description = "Where the game is played once the Captain has released it."
  value       = local.url
}
