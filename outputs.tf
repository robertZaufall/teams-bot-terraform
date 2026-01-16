output "app_id" {
  value       = azuread_application.bot.client_id
  description = "Azure AD Application (client) ID for the bot."
}

output "app_password" {
  value       = azuread_application_password.bot.value
  description = "Client secret for the bot application."
  sensitive   = true
}

output "tenant_id" {
  value       = data.azuread_client_config.current.tenant_id
  description = "Azure AD tenant ID."
}

output "bot_endpoint" {
  value       = local.bot_endpoint
  description = "Bot messaging endpoint configured in Azure Bot Service."
}

output "clawdbot_msteams_config" {
  value = jsonencode({
    msteams = {
      enabled     = true
      appId       = azuread_application.bot.client_id
      appPassword = azuread_application_password.bot.value
      tenantId    = data.azuread_client_config.current.tenant_id
      dmPolicy    = "allowlist"
      groupPolicy = "allowlist"
      webhook = {
        port = var.webhook_port
        path = var.bot_endpoint_path
      }
    }
  })
  description = "JSON snippet for clawdbot.json (use terraform output -raw)."
  sensitive   = true
}
