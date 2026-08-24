resource "azurerm_search_service" "search" {
  name                = "srch-${var.name_prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.search.sku
  replica_count       = var.search.replica_count
  partition_count     = var.search.partition_count
  public_network_access_enabled = false

  identity {
    type = "SystemAssigned"
  }

  tags = var.tags
}

output "search_id" { value = azurerm_search_service.search.id }
output "search_name" { value = azurerm_search_service.search.name }
output "search_endpoint" { value = "https://${azurerm_search_service.search.name}.search.windows.net" }
output "search_principal_id" { value = azurerm_search_service.search.identity[0].principal_id }
