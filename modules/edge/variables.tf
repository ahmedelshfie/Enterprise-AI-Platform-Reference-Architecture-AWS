variable "name" {
  type = string
}

variable "api_gateway_domain_name" {
  type = string
}

variable "api_gateway_stage_name" {
  type = string
}

variable "domain_name" {
  type    = string
  default = null
}

variable "route53_zone_id" {
  type    = string
  default = null
}

variable "tags" {
  type    = map(string)
  default = {}
}
