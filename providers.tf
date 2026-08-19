provider "azurerm" {
  features {}

  # azurerm 4.x wants this set. Use an env var or tfvars — never commit a real subscription.
  subscription_id = var.subscription_id
}
