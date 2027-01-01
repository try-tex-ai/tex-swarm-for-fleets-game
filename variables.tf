variable "repo" {
  description = "Your game's repository on GitHub, as owner/name."
  type        = string
  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.repo))
    error_message = "The repository is owner/name, such as acme/my-game."
  }
}

variable "game" {
  description = "What the game is called, as the agents' instructions name it."
  type        = string
}

variable "url" {
  description = "Where the released game is played. Unset, it is the repository's GitHub Pages address."
  type        = string
  default     = null
}

variable "github_app" {
  description = "Your GitHub App (docs/setup.md, step 3): its Client ID, and the id of its installation, which ends the address of the installation's page."
  type = object({
    client_id       = string
    installation_id = number
  })
}

variable "tool_role" {
  description = "The role that may put the GitHub tool in agents. member is everyone in your org. Another role must have the project General first, or the agents cannot use the tool (docs/safety.md)."
  type        = string
  default     = "member"
}

variable "commit_author" {
  description = "The name and email on the agents' commits. Anyone who can see the repository can read them, so do not put a person's here. An address at example.com belongs to no one."
  type = object({
    name  = string
    email = string
  })
  default = {
    name  = "Game swarm"
    email = "swarm@example.com"
  }
}

variable "notify_email" {
  description = "Members of your Tex org, by sign-in address, emailed when an agent fails or a limit stops it. Empty, Tex emails no one, and a Captain that stops goes unnoticed."
  type        = list(string)
  default     = []
}

variable "models" {
  description = "Models to use in place of the ones in main.tf: `all` for every agent, an agent's name for that one alone, which wins over `all`, and `curator` for the knowledge base's curator, which `all` leaves as it is."
  type        = map(string)
  default     = {}
}
