variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "name_prefix" {
  type = string
}

variable "search" {
  type = object({
    sku             = string
    replica_count   = number
    partition_count = number
  })
}

variable "tags" {
  type = map(string)
}
