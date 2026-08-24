variable "environment" {
  description = "Deployment environment name."
  type        = string
}

variable "location" {
  description = "The Azure region where resources will be deployed."
  type        = string
}

variable "name_prefix" {
  description = "Lowercase, globally unique prefix used for resource names."
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group."
  type        = string
}

variable "custom_domain" {
  description = "Custom hostname for the chatbot web app."
  type        = string
  default     = "rikrit.online"
}

variable "tags" {
  description = "Common tags for all resources."
  type        = map(string)
}

variable "vnet_address_space" {
  description = "Address space for the AI Services VNet."
  type        = list(string)
}

variable "subnet_address_prefixes" {
  description = "Address prefixes keyed by subnet role."
  type        = map(string)
}

variable "private_dns_zones" {
  description = "Private DNS zones keyed by service role."
  type        = map(string)
}

variable "search" {
  description = "Azure AI Search configuration."
  type = object({
    sku             = string
    replica_count   = number
    partition_count = number
  })
}

variable "openai" {
  type = object({
    sku_name         = string
    deployment_name  = string
    model_name       = string
    model_version    = string
    embedding_deployment_name = string
    embedding_model_name      = string
    embedding_model_version   = string
    deployment_sku   = string
    deployment_units = number
  })
}

variable "data" {
  type = object({
    cosmos_consistency  = string
    storage_replication = string
    storage_tier        = string
    storage_hns_enabled = bool
  })
}

variable "compute" {
  type = object({
    service_plan_sku = string
    python_version   = string
  })
}

variable "api_management" {
  type = object({
    publisher_name  = string
    publisher_email = string
    sku_name        = string
  })
}

variable "key_vault" {
  type = object({
    sku_name                   = string
    soft_delete_retention_days = number
    purge_protection_enabled   = bool
  })
}

variable "role_definition_names" {
  type = object({
    openai   = string
    cosmos   = string
    storage  = string
    keyvault = string
  })
}
