resource "azurerm_service_plan" "asp" {
  name                = "asp-${var.name_prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = "Linux"
  sku_name            = var.compute.service_plan_sku
  tags                = var.tags
}

resource "azurerm_linux_web_app" "webapp" {
  name                = "app-${var.name_prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = azurerm_service_plan.asp.id
  https_only          = true
  app_settings        = var.app_settings
  tags                = var.tags

  site_config {
    app_command_line = "uvicorn app:app --host 0.0.0.0 --port 8000"
    application_stack {
      python_version = var.compute.python_version
    }
    vnet_route_all_enabled = true
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [var.identity_id]
  }

  virtual_network_subnet_id = var.webapp_subnet_id
}

output "webapp_id" { value = azurerm_linux_web_app.webapp.id }
output "webapp_name" { value = azurerm_linux_web_app.webapp.name }
output "webapp_default_hostname" { value = azurerm_linux_web_app.webapp.default_hostname }
