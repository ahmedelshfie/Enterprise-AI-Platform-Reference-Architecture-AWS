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

variable "github_owner" {
  description = "GitHub owner/organization"
  type        = string
  default     = ""
}

variable "github_repo" {
  description = "GitHub repository name"
  type        = string
  default     = ""
}

variable "github_branch" {
  description = "GitHub branch for CI/CD"
  type        = string
  default     = "main"
}

# ✅ Made optional with empty default
variable "github_oauth_token" {
  description = "GitHub OAuth token (set via TF_VAR_github_oauth_token env var)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "ecr_repository_name" {
  description = "ECR repository name"
  type        = string
}

variable "ecs_cluster_name" {
  description = "ECS cluster name (optional - skip deploy stage if empty)"
  type        = string
  default     = ""
}

variable "ecs_service_name" {
  description = "ECS service name (optional - skip deploy stage if empty)"
  type        = string
  default     = ""
}

# ✅ Added for S3 source fallback
variable "source_s3_bucket" {
  description = "S3 bucket for source code (used if GitHub token not provided)"
  type        = string
  default     = ""
}

variable "source_s3_key" {
  description = "S3 object key for source code"
  type        = string
  default     = "source.zip"
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
}