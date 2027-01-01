variable "repo" {
  description = "Your game's repository on GitHub, as owner/name."
  type        = string
  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.repo))
    error_message = "The repository is owner/name, such as acme/my-game."
  }
}

variable "project" {
  description = "The project you made in Tex for the swarm (docs/setup.md, step 3), by name. The agents are in it, and it has the repository and no other."
  type        = string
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
