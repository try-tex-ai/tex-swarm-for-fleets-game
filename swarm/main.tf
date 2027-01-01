# What every swarm here is made of. The folder above, and fleets/, each say
# which agents there are and what they are told.

terraform {
  required_version = ">= 1.11"
  required_providers {
    tex = {
      source  = "try-tex-ai/tex"
      version = "~> 0.10"
    }
  }
}

locals {
  knowledge = coalesce(var.knowledge, "${var.folder}/knowledge")
}

# What the agents have learned, across rounds. Every agent reads it, and only
# its curator writes it, from what each session reports.
resource "tex_knowledge_base" "game" {
  name        = var.knowledge_base.name
  description = var.knowledge_base.description
  guidance    = templatefile("${var.folder}/knowledge-base-guidance.md", var.words)

  curator {
    model          = lookup(var.models, "curator", "claude-haiku-5-5")
    tokens_per_day = var.knowledge_base.tokens_per_day
  }

  # Starting pages. Once the curator or a person changes one, it is theirs:
  # a later apply leaves it as it is.
  seed = { for f in fileset(local.knowledge, "**/*.md") : f => file("${local.knowledge}/${f}") }
}

# An agent uses only what its project has: the knowledge base, git and gh, and
# the one repository. An admin says who may use the tool:
# docs/setup.md, step 3.
resource "tex_project_knowledge_base" "game" {
  project        = var.project
  knowledge_base = tex_knowledge_base.game.name
}

resource "tex_project_tool" "github" {
  project = var.project
  tool    = "github"
}

resource "tex_project_repositories" "game" {
  project = var.project
  write   = [var.repo]

  # Tex gives a project with a repository the tool too, when it has none yet.
  depends_on = [tex_project_tool.github]
}

resource "tex_agent" "swarm" {
  for_each = var.agents

  name           = each.key
  project        = var.project
  model          = lookup(var.models, each.key, lookup(var.models, "all", each.value.model))
  knowledge_base = tex_project_knowledge_base.game.knowledge_base

  instructions = join("", [templatefile("${var.folder}/agents/${each.value.file}", merge(var.words, {
    agent = each.key
    game  = var.game
    repo  = var.repo
    url   = var.url
  })), var.also])

  # Of this project's agents, whatever another project's are called.
  allowed_message_senders = each.value.senders

  tools {
    mcp = [{ server = tex_project_tool.github.tool }]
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

  depends_on = [tex_project_repositories.game]
}

resource "tex_tool_policy" "gives_no_work" {
  for_each = toset([for name, a in var.agents : name if !a.gives_work])

  tool     = "tex"
  function = "add_tasks"
  agent    = tex_agent.swarm[each.key].id
  policy   = "never"
}
