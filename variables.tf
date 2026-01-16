variable "build_number" {
  type        = string
  default     = "1.0"
  description = "Build number"
}
variable "release_number" {
  type        = string
  default     = "1"
  description = "Release number"
}

variable "resource_group_name" {
  type        = string
  default     = "clawdbot-teams-rg"
  description = "Resource group name for the Teams bot resources."
}

variable "location" {
  type        = string
  default     = "eastus2"
  description = "Azure region for the resource group."
}

variable "bot_location" {
  type        = string
  default     = "global"
  description = "Azure Bot Service location. Use global for Teams bots."
}

variable "bot_name" {
  type        = string
  default     = "clawdbot-teams-bot"
  description = "Azure Bot Service name and Azure AD app display name."
}

variable "bot_sku" {
  type        = string
  default     = "F0"
  description = "Azure Bot Service SKU (F0 or S1)."

  validation {
    condition     = contains(["F0", "S1"], var.bot_sku)
    error_message = "bot_sku must be F0 or S1."
  }
}

variable "tailscale_hostname" {
  type        = string
  description = "Tailscale Funnel hostname (no scheme), e.g. clawdbot.ts.net."
}

variable "bot_endpoint" {
  type        = string
  default     = ""
  description = "Full bot endpoint URL. Leave empty to build from tailscale_hostname."
}

variable "bot_endpoint_path" {
  type        = string
  default     = "/api/messages"
  description = "Bot endpoint path appended to the hostname."
}

variable "webhook_port" {
  type        = number
  default     = 3978
  description = "Clawdbot webhook port."
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Additional tags to apply to resources."
}
