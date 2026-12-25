# What every swarm here is made of. The folder above, and fleets/, each say
# which agents there are and what they are told.

terraform {
  required_version = ">= 1.11"
  required_providers {
    tex = {
      source  = "try-tex-ai/tex"
      version = "~> 0.7.0"
    }
  }
}

# What the agents have learned, across rounds. Every agent reads it, and only
# its curator writes it, from what each session reports.
resource "tex_knowledge_base" "game" {
  name        = var.knowledge_base.name
  description = var.knowledge_base.description
  guidance    = file("${var.folder}/knowledge-base-guidance.md")

  curator {
    model          = lookup(var.models, "curator", "claude-haiku-5-5")
    tokens_per_day = var.knowledge_base.tokens_per_day
  }

  # Starting pages. Once the curator or a person changes one, it is theirs:
  # a later apply leaves it as it is.
  seed = { for f in fileset("${var.folder}/knowledge", "**/*.md") : f => file("${var.folder}/knowledge/${f}") }
}

resource "tex_agent" "swarm" {
  for_each = var.agents

  name           = each.key
  model          = lookup(var.models, each.key, lookup(var.models, "all", each.value.model))
  knowledge_base = tex_knowledge_base.game.name

  instructions = templatefile("${var.folder}/agents/${each.value.file}", {
    agent = each.key
    game  = var.game
    repo  = var.repo
    url   = var.url
  })

  allowed_message_senders = each.value.senders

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
