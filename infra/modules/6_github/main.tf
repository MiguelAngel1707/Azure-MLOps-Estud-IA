terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# Nombre del resource group sacado del ID: /subscriptions/<sub>/resourceGroups/<rg>
data "azurerm_resource_group" "this" {
  name = split("/", var.resource_group_id)[4]
}

# Identidad administrada (vive en tu suscripcion, no en el directorio de EAFIT)
resource "azurerm_user_assigned_identity" "github" {
  name                = var.app_name
  resource_group_name = data.azurerm_resource_group.this.name
  location            = data.azurerm_resource_group.this.location
}

# Permite que GitHub Actions (rama indicada) se autentique como esta identidad via OIDC
resource "azurerm_federated_identity_credential" "branch" {
  name                      = "github-${var.branch}"
  user_assigned_identity_id = azurerm_user_assigned_identity.github.id
  issuer                    = "https://token.actions.githubusercontent.com"
  subject                   = "repo:${var.github_owner}@255919747/${var.github_repo}@1484982035:ref:refs/heads/${var.branch}"
  audience                  = ["api://AzureADTokenExchange"]
}

resource "azurerm_role_assignment" "github" {
  scope                = var.resource_group_id
  role_definition_name = var.role_name
  principal_id         = azurerm_user_assigned_identity.github.principal_id
  principal_type       = "ServicePrincipal"
}
