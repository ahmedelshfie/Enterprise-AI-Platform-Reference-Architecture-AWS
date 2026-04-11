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

variable "bucket_name" {
  type = string
}

variable "primary_db_arn" {
  type    = string
  default = null
}

variable "create_rds_replica" {
  type    = bool
  default = true
}

variable "db_instance_class" {
  type    = string
  default = "db.t4g.medium"
}

variable "kms_key_arn" {
  type    = string
  default = null
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "environment" {
  description = "Environment name (e.g., prod, dev, staging). Controls backup and protection settings for production."
  type        = string
  default     = "dev"
}
