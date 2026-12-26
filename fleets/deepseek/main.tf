# Fleets built again from its brief, on one model that is not Claude.

terraform {
  required_version = ">= 1.11"
  required_providers {
    tex = {
      source  = "try-tex-ai/tex"
      version = "~> 0.7.0"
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
  build = "deepseek" # and this folder's name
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

module "fleets" {
  source = "../shared"

  build  = local.build
  models = { all = "openrouter/deepseek/deepseek-v4.1-flash-1214" }
  look   = null # its BRIEF.md names the look its graphics round starts from
  # The cheap models take several times the tokens Claude does. No agent should
  # run out in the middle of a job: what stops them is money.
  least_tokens_per_session = 100000000
  # The ones with the longest work get ten times that.
  tokens_per_session = {
    captain        = 1000000000
    engine-coder   = 1000000000
    graphics-coder = 1000000000
    art-director   = 1000000000
    reviewer       = 1000000000
  }
  github_app   = { client_id = "Iv23liqUlB8KQmCzK5d7", installation_id = "196252796" } # Tex Fleets
  notify_email = var.notify_email
}
