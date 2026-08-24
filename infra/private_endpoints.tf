module "pe_openai" {
  source               = "./modules/private_endpoint"
  location             = var.location
  resource_group_name  = var.resource_group_name
  subnet_id            = module.networking.pe_subnet_id
  target_resource_id   = module.ai_services.openai_id
  subresource_names    = ["account"]
  private_dns_zone_ids = [module.networking.private_dns_zone_ids.openai]
  tags                 = local.common_tags
}

module "pe_cosmos" {
  source               = "./modules/private_endpoint"
  location             = var.location
  resource_group_name  = var.resource_group_name
  subnet_id            = module.networking.pe_subnet_id
  target_resource_id   = module.data.cosmos_id
  subresource_names    = ["Sql"]
  private_dns_zone_ids = [module.networking.private_dns_zone_ids.cosmos]
  tags                 = local.common_tags
}

module "pe_storage" {
  source               = "./modules/private_endpoint"
  location             = var.location
  resource_group_name  = var.resource_group_name
  subnet_id            = module.networking.pe_subnet_id
  target_resource_id   = module.data.storage_id
  subresource_names    = ["blob"]
  private_dns_zone_ids = [module.networking.private_dns_zone_ids.storage]
  tags                 = local.common_tags
}

module "pe_keyvault" {
  source               = "./modules/private_endpoint"
  location             = var.location
  resource_group_name  = var.resource_group_name
  subnet_id            = module.networking.pe_subnet_id
  target_resource_id   = module.security.key_vault_id
  subresource_names    = ["vault"]
  private_dns_zone_ids = [module.networking.private_dns_zone_ids.keyvault]
  tags                 = local.common_tags
}

module "pe_search" {
  source               = "./modules/private_endpoint"
  location             = var.location
  resource_group_name  = var.resource_group_name
  subnet_id            = module.networking.pe_subnet_id
  target_resource_id   = module.search.search_id
  subresource_names    = ["searchService"]
  private_dns_zone_ids = [module.networking.private_dns_zone_ids.search]
  tags                 = local.common_tags
}
