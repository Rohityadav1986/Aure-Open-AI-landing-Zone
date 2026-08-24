variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "name_prefix" {
  type = string
}

variable "api_management" {
  type = object({
    publisher_name  = string
    publisher_email = string
    sku_name        = string
  })
}

variable "tags" {
  type = map(string)
}