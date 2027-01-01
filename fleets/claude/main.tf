# The first build of Fleets, by Claude, as it runs.

terraform {
  required_version = ">= 1.11"
  required_providers {
    tex = {
      source  = "try-tex-ai/tex"
      version = "~> 0.10"
    }
    external = {
      source  = "hashicorp/external"
      version = "~> 2.3"
    }
  }
  # ../go names the state's place, outside this checkout.
  backend "local" {}
}

locals {
  build = "claude" # and this folder's name
}

# Whose agents the state holds. With another build's, Terraform would delete
# them to make these, so the provider then has nowhere to go. That also holds
# for a destroy, where Terraform does not enforce the check.
data "external" "state" {
  program = ["python3", "${path.module}/../whose_state.py"]

  lifecycle {
    postcondition {
      condition     = self.result.build == local.build
      error_message = "This state is the ${self.result.build} build's, and these files are the ${local.build} build's. Nothing was changed."
    }
  }
}

provider "tex" {
  url = data.external.state.result.build == local.build ? "https://app.trytex.ai" : "http://another-builds-state.invalid"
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

module "fleets" {
  source = "../shared"

  build        = local.build
  models       = var.models
  at_once      = { engine-coder = 1 } # this build had one engine job at a time
  notify_email = var.notify_email
}
