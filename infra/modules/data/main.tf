resource "azurerm_cosmosdb_account" "cosmos" {
  name                = "cosmos-${var.name_prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  offer_type          = "Standard"
  kind                = "GlobalDocumentDB"
  public_network_access_enabled = false
  tags                = var.tags

  consistency_policy {
    consistency_level = var.data.cosmos_consistency
  }

  geo_location {
    location          = var.location
    failover_priority = 0
  }

  is_virtual_network_filter_enabled = true
}

resource "azurerm_storage_account" "st" {
  name                     = "st${var.name_prefix}"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = var.data.storage_tier
  account_replication_type = var.data.storage_replication
  is_hns_enabled           = var.data.storage_hns_enabled
  min_tls_version          = "TLS1_2"
  public_network_access_enabled = false
  tags                     = var.tags

  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
  }
}

output "cosmos_id" { value = azurerm_cosmosdb_account.cosmos.id }
output "cosmos_name" { value = azurerm_cosmosdb_account.cosmos.name }
output "cosmos_endpoint" { value = azurerm_cosmosdb_account.cosmos.endpoint }
output "storage_id" { value = azurerm_storage_account.st.id }
output "storage_account_url" { value = azurerm_storage_account.st.primary_blob_endpoint }
