locals {
  common_tags = merge(var.tags, { Environment = var.environment })
}

resource "azurerm_log_analytics_workspace" "law" {
  name                = "law-${var.name_prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = local.common_tags
}

resource "azurerm_application_insights" "appinsights" {
  name                = "appi-${var.name_prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  application_type    = "web"
  workspace_id        = azurerm_log_analytics_workspace.law.id
  tags                = local.common_tags
}

# Networking and private DNS
module "networking" {
  source                  = "./modules/networking"
  location                = var.location
  resource_group_name     = var.resource_group_name
  name_prefix             = var.name_prefix
  vnet_address_space      = var.vnet_address_space
  subnet_address_prefixes = var.subnet_address_prefixes
  private_dns_zones       = var.private_dns_zones
  tags                    = local.common_tags
}

# Identity and secrets
module "security" {
  source              = "./modules/security"
  location            = var.location
  resource_group_name = var.resource_group_name
  name_prefix         = var.name_prefix
  key_vault           = var.key_vault
  tags                = local.common_tags

  depends_on = [module.networking]
}

# Azure OpenAI
module "ai_services" {
  source              = "./modules/ai_services"
  location            = var.location
  resource_group_name = var.resource_group_name
  name_prefix         = var.name_prefix
  openai              = var.openai
  tags                = local.common_tags

  depends_on = [module.networking]
}

# Cosmos DB and Storage
module "data" {
  source              = "./modules/data"
  location            = var.location
  resource_group_name = var.resource_group_name
  name_prefix         = var.name_prefix
  data                = var.data
  tags                = local.common_tags

  depends_on = [module.networking]
}

# Grounding and retrieval
module "search" {
  source              = "./modules/search"
  location            = var.location
  resource_group_name = var.resource_group_name
  name_prefix         = var.name_prefix
  search              = var.search
  tags                = local.common_tags

  depends_on = [module.networking]
}

# App Service compute
module "compute" {
  source              = "./modules/compute"
  location            = var.location
  resource_group_name = var.resource_group_name
  name_prefix         = var.name_prefix
  webapp_subnet_id    = module.networking.webapp_subnet_id
  identity_id         = module.security.identity_id
  compute             = var.compute
  app_settings = {
    AZURE_OPENAI_ENDPOINT               = module.ai_services.openai_endpoint
    AZURE_OPENAI_CHAT_DEPLOYMENT        = var.openai.deployment_name
    AZURE_OPENAI_EMBEDDING_DEPLOYMENT   = var.openai.embedding_deployment_name
    AZURE_SEARCH_ENDPOINT               = module.search.search_endpoint
    AZURE_SEARCH_INDEX                  = "documents"
    AZURE_STORAGE_ACCOUNT_URL           = module.data.storage_account_url
    AZURE_STORAGE_CONTAINER             = "documents"
    COSMOS_ENDPOINT                     = module.data.cosmos_endpoint
    COSMOS_DATABASE                     = "genai"
    COSMOS_CONTAINER                    = "conversations"
    APPLICATIONINSIGHTS_CONNECTION_STRING = azurerm_application_insights.appinsights.connection_string
  }
  tags                = local.common_tags

  depends_on = [module.networking]
}

resource "azurerm_app_service_custom_hostname_binding" "chatbot" {
  hostname            = var.custom_domain
  app_service_name    = module.compute.webapp_name
  resource_group_name = var.resource_group_name
}

# API Management integration
module "integration" {
  source              = "./modules/integration"
  location            = var.location
  resource_group_name = var.resource_group_name
  name_prefix         = var.name_prefix
  api_management      = var.api_management
  tags                = local.common_tags

  depends_on = [module.networking]
}

# Managed identity role assignments
resource "azurerm_role_assignment" "openai_user" {
  scope                = module.ai_services.openai_id
  role_definition_name = var.role_definition_names.openai
  principal_id         = module.security.identity_principal_id
}

resource "azurerm_role_assignment" "search_index_data_contributor" {
  scope                = module.search.search_id
  role_definition_name = "Search Index Data Contributor"
  principal_id         = module.security.identity_principal_id
}

resource "azurerm_cosmosdb_sql_role_assignment" "cosmos_data_contributor" {
  resource_group_name = var.resource_group_name
  account_name        = module.data.cosmos_name
  scope               = module.data.cosmos_id
  role_definition_id  = "${module.data.cosmos_id}/sqlRoleDefinitions/00000000-0000-0000-0000-000000000002"
  principal_id        = module.security.identity_principal_id
}

resource "azurerm_role_assignment" "storage_blob_contributor" {
  scope                = module.data.storage_id
  role_definition_name = var.role_definition_names.storage
  principal_id         = module.security.identity_principal_id
}

resource "azurerm_role_assignment" "key_vault_secrets_user" {
  scope                = module.security.key_vault_id
  role_definition_name = var.role_definition_names.keyvault
  principal_id         = module.security.identity_principal_id
}
