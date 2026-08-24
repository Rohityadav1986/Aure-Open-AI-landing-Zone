resource "azurerm_api_management" "apim" {
  name                = "apim-${var.name_prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  publisher_name      = var.api_management.publisher_name
  publisher_email     = var.api_management.publisher_email
  sku_name            = var.api_management.sku_name
  tags                = var.tags
}

output "apim_id" { value = azurerm_api_management.apim.id }
