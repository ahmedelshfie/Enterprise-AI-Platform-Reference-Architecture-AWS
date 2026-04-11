variable "name" {
  type = string
}

variable "region" {
  type = string
}

variable "azs" {
  type = list(string)
}

variable "vpc_cidr" {
  type = string
}

variable "public_subnet_cidrs" {
  type = list(string)
}

variable "private_subnet_cidrs" {
  type = list(string)
}

variable "endpoint_subnet_cidrs" {
  type = list(string)
}

variable "private_hosted_zone" {
  type = string
}

variable "interface_endpoints" {
  type    = list(string)
  default = []
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "environment" {
  description = "Environment name (e.g., prod, dev, staging). Controls protection settings for production."
  type        = string
  default     = "dev"
}
