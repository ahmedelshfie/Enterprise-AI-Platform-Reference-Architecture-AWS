variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "enterprise-aws"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
}

variable "owner" {
  description = "Owner of the resources"
  type        = string
  default     = "platform-team"
}

variable "primary_region" {
  description = "Primary AWS region"
  type        = string
  default     = "us-east-1"
}

variable "dr_region" {
  description = "Disaster Recovery AWS region"
  type        = string
  default     = "us-west-2"
}

variable "vpc_cidr" {
  description = "CIDR block for Hub VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "production_vpc_cidr" {
  description = "CIDR block for Production VPC"
  type        = string
  default     = "10.1.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "dr_availability_zones" {
  description = "List of DR availability zones"
  type        = list(string)
  default     = ["us-west-2a", "us-west-2b", "us-west-2c"]
}

variable "enable_dr" {
  description = "Enable Disaster Recovery setup"
  type        = bool
  default     = true
}

variable "enable_monitoring" {
  description = "Enable monitoring and observability"
  type        = bool
  default     = true
}

# tflint-ignore: terraform_unused_declarations
variable "enable_cicd" {
  description = "Enable CI/CD pipeline"
  type        = bool
  default     = true
}

variable "domain_name" {
  description = "Domain name for the application"
  type        = string
  default     = "example.com"
}

variable "ssl_certificate_arn" {
  description = "ARN of SSL certificate for CloudFront"
  type        = string
  default     = ""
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

# ✅ ADDED: Missing github_oauth_token variable
variable "github_oauth_token" {
  description = "GitHub OAuth token for CI/CD (set via TF_VAR_github_oauth_token env var)"
  type        = string
  default     = ""
  sensitive   = true
}

# tflint-ignore: terraform_unused_declarations
variable "jwt_secret_arn" {
  description = "ARN of the JWT secret in AWS Secrets Manager"
  type        = string
  default     = "" 
  sensitive   = true # Marks output as hidden in logs
  nullable    = true
}

# tflint-ignore: terraform_unused_declarations
variable "db_password_secret_arn" {
  description = "ARN of the database password secret in AWS Secrets Manager"
  type        = string
  default     = "" 
  sensitive   = true
  nullable    = true
}

# tflint-ignore: terraform_unused_declarations
variable "database_password" {
  description = "Database password (use with caution; prefer secrets manager)"
  type        = string
  default     = ""
  nullable    = true
  sensitive   = true
}