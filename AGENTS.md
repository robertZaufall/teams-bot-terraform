# AGENTS

Repo-specific guidance for coding agents.

## Scope
- This repo provisions Azure AD + Azure Bot Service resources for a Teams bot.
- Terraform reads Azure credentials from `azure_credentials.json` in the repo root.

## Guardrails
- Do not modify `azure_credentials.json`, `config.azurerm.tfbackend`, or any `*.tfvars` values unless explicitly asked.
- Keep the bot app single-tenant (`AzureADMyOrg`) and the bot service `SingleTenant` unless the user requests otherwise.
- Prefer updating Terraform code over manual portal steps.

## Common commands
- `terraform init -backend-config="config.azurerm.tfbackend" -upgrade`
- `terraform plan`
- `terraform apply -auto-approve`
- `terraform output -raw clawdbot_msteams_config`

## Files of interest
- `main.tf` – core resources (Azure AD app, service principal, bot service, Teams channel)
- `variables.tf` – input variables
- `outputs.tf` – app credentials + Clawdbot JSON output
- `README.md` – setup and usage
