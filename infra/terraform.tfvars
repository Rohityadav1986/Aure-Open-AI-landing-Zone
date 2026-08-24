# Environment and naming
environment         = "dev"
location            = "East US 2"
name_prefix         = "ailzdev0824"
resource_group_name = "rg-ailz-dev-eus2"
custom_domain       = "rikrit.online"

# Governance and tagging
tags = {
  Environment = "dev"
  Project     = "AI-Landing-Zone"
  ManagedBy   = "Terraform"
}

# Networking
vnet_address_space = ["10.1.0.0/16"]

subnet_address_prefixes = {
  apim              = "10.1.1.0/24"
  appgw             = "10.1.2.0/24"
  webapp            = "10.1.3.0/24"
  private_endpoints = "10.1.4.0/24"
}

# Private DNS
private_dns_zones = {
  openai   = "privatelink.openai.azure.com"
  cosmos   = "privatelink.documents.azure.com"
  storage  = "privatelink.blob.core.windows.net"
  keyvault = "privatelink.vaultcore.azure.net"
  search   = "privatelink.search.windows.net"
}

# Azure AI Search
search = {
  sku             = "basic"
  replica_count   = 1
  partition_count = 1
}

# Azure OpenAI
openai = {
  sku_name         = "S0"
  deployment_name  = "gpt-4"
  model_name       = "gpt-4o"
  model_version    = "2024-11-20"
  embedding_deployment_name = "text-embedding-3-small"
  embedding_model_name      = "text-embedding-3-small"
  embedding_model_version   = "1"
  deployment_sku   = "Standard"
  deployment_units = 1
}

# Data services
data = {
  cosmos_consistency  = "Session"
  storage_replication = "LRS"
  storage_tier        = "Standard"
  storage_hns_enabled = true
}

# Compute and application runtime
compute = {
  service_plan_sku = "P1v3"
  python_version   = "3.11"
}

# API Management
api_management = {
  publisher_name  = "AI Landing Zone Dev"
  publisher_email = "admin@example.com"
  sku_name        = "Developer_1"
}

# Key Vault
key_vault = {
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  purge_protection_enabled   = false
}

# RBAC
role_definition_names = {
  openai   = "Cognitive Services OpenAI User"
  cosmos   = "Cosmos DB Built-in Data Contributor"
  storage  = "Storage Blob Data Contributor"
  keyvault = "Key Vault Secrets User"
}