variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "name_prefix" {
  type = string
}

variable "key_vault" {
  type = object({
    sku_name                   = string
    soft_delete_retention_days = number
    purge_protection_enabled   = bool
  })
}

variable "tags" {
  type = map(string)
}