variable "project_name" {
  type        = string
  description = "Project/platform name prefix."
}

variable "environment" {
  type        = string
  description = "Environment name."
  default     = "dr"
}

variable "dr_region" {
  type        = string
  description = "Disaster recovery AWS region."
}

variable "dr_azs" {
  type        = list(string)
  description = "DR region AZs."
}

variable "dr_vpc_cidr" {
  type = string
}

variable "dr_public_subnet_cidrs" {
  type = list(string)
}

variable "dr_private_subnet_cidrs" {
  type = list(string)
}

variable "permissions_boundary_arn" {
  type        = string
  description = "Permissions boundary ARN exported from envs/prod."
  default     = null
}

variable "primary_db_arn" {
  type        = string
  description = "Optional primary DB ARN exported from envs/prod for cross-region RDS replication."
  default     = null
}

variable "create_rds_dr_replica" {
  type    = bool
  default = true
}

variable "dr_bucket_name" {
  type        = string
  description = "Explicit DR bucket name. If null, a deterministic name based on project/environment/region/account is used."
  default     = null
}

variable "create_dr_shared_kms" {
  type        = bool
  description = "Create a regional KMS key in the DR stack for backup/recovery resources."
  default     = true
}

variable "enable_dr_shared_ecr" {
  type        = bool
  description = "Create DR-region ECR repositories that mirror the prod repository names."
  default     = false
}

variable "ecr_repositories" {
  type    = list(string)
  default = ["app", "ml-inference", "platform-jobs"]
}

variable "enable_cicd" {
  type    = bool
  default = false
}

variable "github_connection_arn" {
  type        = string
  description = "Existing CodeStar connection ARN for GitHub."
  default     = null
}

variable "github_repository_id" {
  type        = string
  description = "GitHub repository in owner/repo format."
  default     = null
}

variable "github_branch" {
  type    = string
  default = "main"
}

variable "ecr_repository_url" {
  type        = string
  description = "ECR repository URL for the DR application image."
}
