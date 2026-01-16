locals {
  resource_tags = merge(
    {
      build   = var.build_number
      release = var.release_number
    },
    var.tags
  )

  default_bot_endpoint = "https://${var.tailscale_hostname}${var.bot_endpoint_path}"
  bot_endpoint         = length(trimspace(var.bot_endpoint)) > 0 ? var.bot_endpoint : local.default_bot_endpoint
}

resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.resource_tags
}

data "azuread_client_config" "current" {}

resource "azuread_application" "bot" {
  display_name     = var.bot_name
  sign_in_audience = "AzureADMyOrg"
}

resource "azuread_application_password" "bot" {
  application_id = azuread_application.bot.id
  display_name   = "terraform-generated"
}

resource "azuread_service_principal" "bot" {
  client_id = azuread_application.bot.client_id
}

resource "azurerm_bot_service_azure_bot" "bot" {
  name                    = var.bot_name
  location                = var.bot_location
  resource_group_name     = azurerm_resource_group.rg.name
  sku                     = var.bot_sku
  microsoft_app_id        = azuread_application.bot.client_id
  microsoft_app_type      = "SingleTenant"
  microsoft_app_tenant_id = data.azuread_client_config.current.tenant_id
  endpoint                = local.bot_endpoint
  tags                    = local.resource_tags
}

resource "azurerm_bot_channel_ms_teams" "teams" {
  bot_name            = azurerm_bot_service_azure_bot.bot.name
  location            = var.bot_location
  resource_group_name = azurerm_resource_group.rg.name
}
