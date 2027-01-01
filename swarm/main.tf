# What every swarm here is made of. The folder above, and fleets/, each say
# which agents there are and what they are told.

terraform {
  required_version = ">= 1.11"
  required_providers {
    tex = {
      source  = "try-tex-ai/tex"
      version = "~> 0.9"
    }
  }
}

locals {
  knowledge = coalesce(var.knowledge, "${var.folder}/knowledge")

  # An agent's name where the words mean the agent: in code, in a heading, or
  # signing a commit.
  names = "/(`|# |Agent: )(${join("|", keys(var.agents))})(`|\n)/"
}

# What the agents have learned, across rounds. Every agent reads it, and only
# its curator writes it, from what each session reports.
resource "tex_knowledge_base" "game" {
  name        = var.knowledge_base.name
  description = var.knowledge_base.description
  guidance    = replace(templatefile("${var.folder}/knowledge-base-guidance.md", var.words), local.names, "$${1}${var.prefix}$${2}$${3}")

  curator {
    model          = lookup(var.models, "curator", "claude-haiku-5-5")
    tokens_per_day = var.knowledge_base.tokens_per_day
  }

  # Starting pages. Once the curator or a person changes one, it is theirs:
  # a later apply leaves it as it is.
  seed = { for f in fileset(local.knowledge, "**/*.md") : f => file("${local.knowledge}/${f}") }
}

# An agent reads only what its project has. General is the project of an
# agent that names none.
resource "tex_project_knowledge_base" "game" {
  project        = "general"
  knowledge_base = tex_knowledge_base.game.name

  lifecycle {
    create_before_destroy = true
  }
}

resource "tex_agent" "swarm" {
  for_each = var.agents

  name           = "${var.prefix}${each.key}"
  model          = lookup(var.models, each.key, lookup(var.models, "all", each.value.model))
  knowledge_base = tex_project_knowledge_base.game.knowledge_base

  # The instructions name the other agents, so those names take the prefix too.
  instructions = join("", [replace(
    templatefile("${var.folder}/agents/${each.value.file}", merge(var.words, {
      agent = "${var.prefix}${each.key}"
      game  = var.game
      repo  = var.repo
      url   = var.url
    })),
    local.names, "$${1}${var.prefix}$${2}$${3}"
  ), var.also])

  allowed_message_senders = [for s in each.value.senders : replace(s, "/^agent:/", "agent:${var.prefix}")]

  tools {
    mcp = [{ server = var.github_tool }]
  }

  dynamic "sandbox" {
    for_each = length(each.value.egress) > 0 ? [each.value.egress] : []
    content {
      egress = sandbox.value
    }
  }

  # attempts: a run that breaks, as when a model is overloaded, is tried once
  # more before it counts as failed.
  queue {
    at_once  = each.value.at_once
    attempts = 2
  }

  budget {
    dollars_per_day    = each.value.dollars
    tokens_per_session = each.value.tokens
    max_turns          = each.value.turns
  }

  dynamic "notify" {
    for_each = length(var.notify_email) > 0 ? [var.notify_email] : []
    content {
      email {
        to = notify.value
        on = ["failed", "needs_you"]
      }
    }
  }
}

resource "tex_tool_policy" "gives_no_work" {
  for_each = toset([for name, a in var.agents : name if !a.gives_work])

  tool     = "tex"
  function = "add_tasks"
  agent    = tex_agent.swarm[each.key].name
  policy   = "never"
}
