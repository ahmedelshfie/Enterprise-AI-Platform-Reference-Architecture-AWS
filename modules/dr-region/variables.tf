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

variable "dr_region" {
  description = "DR region"
  type        = string
}

variable "dr_vpc_cidr" {
  description = "DR VPC CIDR"
  type        = string
}

variable "dr_availability_zones" {
  description = "DR availability zones"
  type        = list(string)
}

variable "primary_rds_arn" {
  description = "Primary RDS ARN"
  type        = string
}

variable "primary_rds_identifier" {
  description = "Primary RDS identifier"
  type        = string
}

variable "primary_dynamodb_table" {
  description = "Primary DynamoDB table name"
  type        = string
}

variable "primary_s3_bucket" {
  description = "Primary S3 bucket name"
  type        = string
}

# ✅ ADDED: Missing variables for S3 replication
variable "primary_s3_bucket_arn" {
  description = "Primary S3 bucket ARN"
  type        = string
}

variable "primary_s3_kms_key_arn" {
  description = "Primary S3 KMS key ARN"
  type        = string
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
}