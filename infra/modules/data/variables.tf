variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "name_prefix" {
  type = string
}

variable "data" {
  type = object({
    cosmos_consistency  = string
    storage_replication = string
    storage_tier        = string
    storage_hns_enabled = bool
  })
}

variable "tags" {
  type = map(string)
}