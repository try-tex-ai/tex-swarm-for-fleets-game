# The swarm that builds Fleets: its agents, what each is told, and their limits.
# Each folder beside this one is one build of the game by it. With no setting
# given, this is the first build.

terraform {
  required_version = ">= 1.11"
  required_providers {
    tex = {
      source  = "try-tex-ai/tex"
      version = "~> 0.9"
    }
  }
}

variable "build" {
  description = "What a second build is called, such as deepseek. Its agents, knowledge base and tool are then deepseek-captain, fleets-deepseek and so on. claude is the first build, whose agents, knowledge base and tool have the plain names. Every build's repository and address carry its name: fleets-claude, fleets-deepseek."
  type        = string
  default     = "claude"

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,15}$", var.build))
    error_message = "build is one short word of small letters and digits, such as deepseek."
  }
}

variable "models" {
  description = "Models to use in place of the ones below: `all` for every agent, an agent's name, without the build's, for that one alone, which wins over `all`, and `curator` for the knowledge base's curator, which `all` leaves as it is."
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
  description = "An agent's limit on tokens a session, by its name without the build's, in place of what its own limit below and least_tokens_per_session give it."
  type        = map(number)
  default     = {}
}

variable "at_once" {
  description = "How many tasks an agent works on at the same time, by its name without the build's, in place of its own number below."
  type        = map(number)
  default     = {}
}

variable "github_app" {
  description = "The GitHub App the build's own tool acts as: its Client ID and its installation's number. Without it the agents use fleets-github, which was made on the Tools page."
  type        = object({ client_id = string, installation_id = string })
  default     = null

  validation {
    condition     = (var.github_app == null) == (var.build == "claude")
    error_message = "A second build needs github_app, for a tool of its own: fleets-github reaches the first build's repository."
  }
  validation {
    condition     = var.github_app == null || try(var.github_app.client_id != "CLIENT-ID" && can(regex("^[0-9]+$", var.github_app.installation_id)), false)
    error_message = "github_app still needs the app's Client ID and its installation's number."
  }
}

variable "notify_email" {
  description = "Members of the Tex org emailed when an agent fails or a limit stops it."
  type        = list(string)
}

locals {
  # Everything a build is called comes from its one name. The first build's
  # agents, knowledge base and tool have none in theirs. Its repository does.
  prefix    = var.build == "claude" ? "" : "${var.build}-"
  name      = var.build == "claude" ? "fleets" : "fleets-${var.build}"
  repo_name = "fleets-${var.build}"
  repo      = "try-tex-ai/${local.repo_name}"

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

# git and gh, as the swarm's GitHub App. Tex sends only the requests named
# here: git for this one repository, GitHub's API for it, and GraphQL, which gh
# needs for pull requests and which no path can narrow.
resource "tex_tool" "github" {
  count = var.github_app == null ? 0 : 1
  name  = "${local.name}-github"

  cli {
    hosts = [
      {
        host = "api.github.com"
        requests = concat(
          [{ method = "POST", path = "/graphql" }],
          flatten([for m in ["GET", "POST", "PUT", "PATCH", "DELETE"] : [
            { method = m, path = "/repos/${local.repo}" },
            { method = m, path = "/repos/${local.repo}/**" },
          ]]),
        )
      },
      {
        host = "github.com"
        auth = "basic"
        user = "x-access-token"
        requests = flatten([for r in [local.repo, "${local.repo}.git"] : [
          { method = "GET", path = "/${r}/info/refs" },
          { method = "POST", path = "/${r}/git-upload-pack" },
          { method = "POST", path = "/${r}/git-receive-pack" },
        ]])
      },
    ]
    # Not raw.githubusercontent.com, which serves every public repository's files.
    allow = ["*.actions.githubusercontent.com"]
    env = {
      GH_TOKEN            = "tex-proxy-injected"
      GIT_AUTHOR_NAME     = "Tex"
      GIT_AUTHOR_EMAIL    = "support@trytex.ai"
      GIT_COMMITTER_NAME  = "Tex"
      GIT_COMMITTER_EMAIL = "support@trytex.ai"
    }
  }

  credential {
    kind      = "github-app"
    client_id = var.github_app.client_id
    token_url = "https://api.github.com/app/installations/${var.github_app.installation_id}/access_tokens"
    scopes    = [local.repo_name]
  }
}

# General starts with every tool; where an admin has listed its tools instead,
# add this one to the list. An agent there uses only the tools that a role with
# General has: everyone is member.
resource "tex_role_tool" "github" {
  count = var.github_app == null ? 0 : 1
  role  = "member"
  tool  = tex_tool.github[0].name
}

module "swarm" {
  source = "../../swarm"

  folder    = path.module
  knowledge = "${path.root}/knowledge"
  game      = "Fleets"
  repo      = local.repo
  url       = "https://try-tex-ai.github.io/${local.repo_name}/"
  prefix    = local.prefix
  agents = { for name, a in local.agents : name => merge(a, {
    dollars = min(a.dollars, var.most_dollars_a_day)
    tokens  = lookup(var.tokens_per_session, name, max(a.tokens, var.least_tokens_per_session))
    at_once = lookup(var.at_once, name, a.at_once)
  }) }
  models       = var.models
  words        = { look = var.look, build = var.build }
  notify_email = var.notify_email
  github_tool  = var.github_app == null ? "fleets-github" : tex_role_tool.github[0].tool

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
    name           = local.name
    description    = "What the agents that build Fleets, a small browser game, have learned across rounds: what the player wants, what makes a match fair, how the game is built, and the mistakes reviews caught."
    tokens_per_day = 10000000
  }
}
