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

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs"
  type        = list(string)
}

variable "compute_security_group_id" {
  description = "Security group ID for compute resources"
  type        = string
  default     = ""
}

variable "dr_region" {
  description = "DR region"
  type        = string
}

variable "enable_dr" {
  description = "Enable Disaster Recovery"
  type        = bool
}

variable "dr_s3_bucket_arn" {
  description = "DR S3 bucket ARN"
  type        = string
  default     = ""
}

variable "dr_s3_kms_key_arn" {
  description = "DR S3 KMS key ARN"
  type        = string
  default     = ""
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
}