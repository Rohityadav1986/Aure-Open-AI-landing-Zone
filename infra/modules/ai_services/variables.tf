variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "name_prefix" {
  type = string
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

variable "tags" {
  type = map(string)
}