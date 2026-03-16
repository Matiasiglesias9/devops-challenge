# ---------------------------------------------------------------------------
# Remote State Configuration – Dev Environment
#
# This file shows how remote state would be configured using an Azure Storage
# Account backend.  Values are placeholders — uncomment and fill in real
# values when deploying to a live environment.
# ---------------------------------------------------------------------------

# terraform {
#   backend "azurerm" {
#     resource_group_name  = "rg-terraform-state"
#     storage_account_name = "stterraformstatedev"
#     container_name       = "tfstate"
#     key                  = "dev/terraform.tfstate"
#   }
# }
