variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "name_suffix" {
  description = "Unique name suffix"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for Hub VPC"
  type        = string
}

variable "production_vpc_cidr" {
  description = "CIDR block for Production VPC"
  type        = string
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
}

variable "dr_availability_zones" {
  description = "List of DR availability zones"
  type        = list(string)
}

variable "enable_dr" {
  description = "Enable Disaster Recovery"
  type        = bool
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
}