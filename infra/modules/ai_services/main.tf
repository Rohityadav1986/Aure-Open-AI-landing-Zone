resource "azurerm_cognitive_account" "openai" {
  name                  = "cog-${var.name_prefix}"
  location              = var.location
  resource_group_name   = var.resource_group_name
  kind                  = "OpenAI"
  sku_name              = var.openai.sku_name
  custom_subdomain_name = "cog-${var.name_prefix}"
  public_network_access_enabled = false
  tags                  = var.tags

  network_acls {
    default_action = "Deny"
  }
}

resource "azurerm_cognitive_deployment" "gpt4" {
  name                 = var.openai.deployment_name
  cognitive_account_id = azurerm_cognitive_account.openai.id
  model {
    format  = "OpenAI"
    name    = var.openai.model_name
    version = var.openai.model_version
  }
  sku {
    name     = var.openai.deployment_sku
    capacity = var.openai.deployment_units
  }
}

resource "azurerm_cognitive_deployment" "embeddings" {
  name                 = var.openai.embedding_deployment_name
  cognitive_account_id = azurerm_cognitive_account.openai.id
  model {
    format  = "OpenAI"
    name    = var.openai.embedding_model_name
    version = var.openai.embedding_model_version
  }
  sku {
    name     = var.openai.deployment_sku
    capacity = var.openai.deployment_units
  }
}

output "openai_id" { value = azurerm_cognitive_account.openai.id }
output "openai_endpoint" { value = azurerm_cognitive_account.openai.endpoint }
