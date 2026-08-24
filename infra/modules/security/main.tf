resource "azurerm_user_assigned_identity" "ai_identity" {
  name                = "id-${var.name_prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_key_vault" "kv" {
  name                        = "kv-${var.name_prefix}"
  location                    = var.location
  resource_group_name         = var.resource_group_name
  enabled_for_disk_encryption = true
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  soft_delete_retention_days  = var.key_vault.soft_delete_retention_days
  purge_protection_enabled    = var.key_vault.purge_protection_enabled
  sku_name                    = var.key_vault.sku_name
  tags                        = var.tags

  network_acls {
    bypass         = "AzureServices"
    default_action = "Deny"
  }
}

data "azurerm_client_config" "current" {}

output "identity_id" { value = azurerm_user_assigned_identity.ai_identity.id }
output "identity_client_id" { value = azurerm_user_assigned_identity.ai_identity.client_id }
output "identity_principal_id" { value = azurerm_user_assigned_identity.ai_identity.principal_id }
output "key_vault_id" { value = azurerm_key_vault.kv.id }
