variable "folder" {
  description = "Where the swarm's words are: agents/, with each agent's instructions, knowledge/, with the knowledge base's first pages, and knowledge-base-guidance.md, for its curator."
  type        = string
}

variable "game" {
  description = "What the game is called."
  type        = string
}

variable "repo" {
  description = "The game's repository on GitHub, as owner/name."
  type        = string
}

variable "url" {
  description = "Where the released game is played."
  type        = string
}

variable "agents" {
  description = <<-EOT
    The agents, by name.

    file: its instructions, in the folder's agents/.
    model: what it runs on when var.models does not say.
    senders: who may give it work, or write to it. An agent hears back from
    another only when its own list names that one, so each list holds who gives
    it work and who reports to it.
    at_once: how many tasks it works on at the same time.
    dollars: what its sessions of the last 24 hours may cost before its next
    task waits. It is checked before a task starts: a running session goes on
    past it, until its own tokens run out.
    tokens: what one session may use. Cached tokens count too.
    turns: both how many steps one turn takes on Claude Code and how many
    messages a session takes. Codex, which runs every model but Claude, has no
    limit on steps.
    egress: hosts its sandbox may reach besides GitHub.
    gives_work: false for one that only judges. The coders hear from it, so it
    could give them work; Tex then refuses the call, and its answer goes back
    as a report instead.
  EOT
  type = map(object({
    file       = string
    model      = string
    senders    = list(string)
    at_once    = number
    dollars    = number
    tokens     = number
    turns      = number
    egress     = optional(list(string), [])
    gives_work = optional(bool, true)
  }))
}

variable "models" {
  description = "Models to use in place of the ones above: by an agent's name, `all` for every agent not named, and `curator` for the knowledge base's."
  type        = map(string)
  default     = {}

  validation {
    condition     = length(setsubtract(keys(var.models), concat(["all", "curator"], keys(var.agents)))) == 0
    error_message = "models takes all, curator and the agents' names: ${join(", ", keys(var.agents))}."
  }
  validation {
    condition     = !startswith(lower(lookup(var.models, "curator", "")), "openrouter/")
    error_message = "The curator runs on Anthropic's or OpenAI's models only, such as claude-haiku-5-5 or gpt-6-luna, not through OpenRouter."
  }
}

variable "knowledge_base" {
  description = "The knowledge base's name, what it is for, and how many tokens a day its curator may use."
  type = object({
    name           = string
    description    = string
    tokens_per_day = number
  })
}

variable "github_tool" {
  description = "The name of the tool through which the agents use GitHub."
  type        = string
}

variable "notify_email" {
  description = "Members of the Tex org emailed when an agent fails or a limit stops it."
  type        = list(string)
}

variable "prefix" {
  description = "Goes before every agent's name, so that two swarms can share an org, such as \"deepseek-\". Changing it later deletes the agents and makes new ones."
  type        = string
  default     = ""
}

variable "knowledge" {
  description = "Where the knowledge base's first pages are, when not in the folder's knowledge/."
  type        = string
  default     = null
}

variable "words" {
  description = "What the instructions may use besides agent, game, repo and url."
  type        = any
  default     = {}
}

variable "also" {
  description = "Goes at the end of every agent's instructions."
  type        = string
  default     = ""
}
