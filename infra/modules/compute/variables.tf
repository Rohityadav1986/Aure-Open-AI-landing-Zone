variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "name_prefix" {
  type = string
}

variable "webapp_subnet_id" {
  type = string
}

variable "identity_id" {
  type = string
}

variable "compute" {
  type = object({
    service_plan_sku = string
    python_version   = string
  })
}

variable "tags" {
  type = map(string)
}

variable "app_settings" {
  type    = map(string)
  default = {}
}