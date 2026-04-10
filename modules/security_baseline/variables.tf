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

variable "enable_nist_compliance" {
  description = "Enable NIST Cybersecurity Framework compliance checks in Security Hub"
  type        = bool
  default     = false
}
