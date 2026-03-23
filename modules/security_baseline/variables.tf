variable "name" {
  type = string
}

variable "create_organization" {
  type    = bool
  default = false
}

variable "enable_config_aggregator" {
  type    = bool
  default = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
