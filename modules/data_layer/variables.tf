variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "client_sg_ids" {
  type = list(string)
}

variable "db_name" {
  type = string
}

variable "db_username" {
  type = string
}

variable "db_instance_class" {
  type    = string
  default = "db.t4g.medium"
}

variable "dr_region" {
  type = string
}

variable "enable_dr_replica" {
  type    = bool
  default = true
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "environment" {
  description = "Environment name (e.g., prod, dev, staging). Used for conditional resource configuration."
  type        = string
  default     = "dev"
}
