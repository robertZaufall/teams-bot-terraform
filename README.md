# Teams Bot Terraform

Terraform for provisioning the Azure AD app registration and Azure Bot Service needed to connect Microsoft Teams to Clawdbot via Tailscale Funnel.

## What gets created

- Azure AD Application (single-tenant)
- Azure AD Service Principal (Enterprise application)
- Azure AD Application Password (client secret)
- Azure Bot Service (Azure Bot)
- Microsoft Teams bot channel registration

## Configure and deploy

### Login
```bash
az login

# Login with a specific tenant ID
az login --tenant {tenant}

# Set the active subscription
az account set --subscription "{subscription}"
```

### Create Service Principal and write to file (Terraform credentials)
```bash
# Create a service principal with the Owner role
az ad sp create-for-rbac --role="Owner" --scopes="/subscriptions/{subscription}" --sdk-auth > azure_credentials.json
```

This repo reads `azure_credentials.json` from the workspace root (see `provider.tf`).

Optional: If you add API permissions to the app registration and need admin consent, run:
```bash
./grant_app_consent.sh '<app-id>'
```

### Initialize Terraform and remote state (if applicable)
```bash
terraform init -backend-config="config.azurerm.tfbackend" -upgrade
```
- State is stored in a central/global (non-RG-specific) Azure Storage Account configured in `config.azurerm.tfbackend`. Adjust that file to match your shared Storage Account and container.
- For simple local state, remove the `-backend-config="config.azurerm.tfbackend"` flag and re-run `terraform init` (optionally after `rm -rf .terraform`) so state stays in the workspace.

### Configure variables
Set regions and names in `terraform.tfvars` before planning/applying.

#### Teams bot variables
```hcl
resource_group_name = "clawdbot-teams-rg"
location            = "eastus2"
bot_location        = "global"
bot_name            = "clawdbot-teams-bot"
bot_sku             = "F0" # or S1
tailscale_hostname  = "your-hostname.ts.net"

# Optional overrides
# bot_endpoint       = "https://your-hostname.ts.net/api/messages"
# bot_endpoint_path  = "/api/messages"
# webhook_port       = 3978
```

The bot endpoint defaults to `https://<tailscale-hostname>/api/messages` when `bot_endpoint` is empty.

### Plan and apply
```bash
terraform plan
terraform apply -auto-approve
```

### Get Teams bot outputs
```bash
terraform output app_id
terraform output -raw app_password
terraform output tenant_id
terraform output -raw clawdbot_msteams_config
```

### Tailscale Funnel setup
```bash
tailscale funnel 3978
```

Or in `clawdbot.json`:
```json
{
  "gateway": {
    "tailscale": {
      "mode": "funnel"
    }
  }
}
```

### Teams app manifest (optional)
Create a `manifest.json` with:
- Bot ID: `app_id`
- Bot endpoint: `https://<tailscale-hostname>/api/messages`
- Permissions: `personal`, `team`, `groupchat`

### Teams Admin Center notes
- Ensure the app is **Allowed** in Teams Admin Center.
- Check the **Permission policy** assigned to your user if you see “Permissions needed” when adding the app.

## Infrastructure

https://docs.clawd.bot/channels/msteams

### Tailscale

- Enable MagicDNS in Tailscale admin console https://login.tailscale.com/admin/dns
- Create a certificate if needed: tailscale cert "masters-macbook-pro.taile27d.ts.net"
- tailscale funnel 3978
- tailscale funnel status

### Teams

- https://dev.teams.microsoft.com/apps
- https://admin.teams.microsoft.com/policies/manage-apps


## Common Terraform commands
```bash
terraform init
terraform init -backend-config="config.azurerm.tfbackend" -upgrade
terraform validate
terraform plan
terraform apply -auto-approve
terraform destroy
terraform show
terraform state list
terraform state
terraform output <output_definition>
```
