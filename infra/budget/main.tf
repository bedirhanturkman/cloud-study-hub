terraform {
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = "= 4.81.0" }
  }
  backend "s3" {
    bucket       = "cloud-study-hub-tf-state-1jzpe9no"
    key          = "budget/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
}

resource "azurerm_consumption_budget_subscription" "study" {
  name            = "CloudStudyHub-Budget"
  subscription_id = "/subscriptions/3a67a7fc-a22b-49ba-ad1b-0188781c78d1"
  amount          = 5
  time_grain      = "Monthly"

  time_period {
    start_date = "2026-12-01T00:00:00Z"
  }

  notification {
    enabled       = true
    threshold     = 80
    operator      = "GreaterThanOrEqualTo"
    contact_roles = ["Owner"]
  }

  notification {
    enabled       = true
    threshold     = 100
    operator      = "GreaterThanOrEqualTo"
    contact_roles = ["Owner"]
  }
}
