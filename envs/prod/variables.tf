variable "project_name" {
  type        = string
  description = "Project/platform name prefix."
}

variable "environment" {
  type        = string
  description = "Environment name."
  default     = "prod"
}

variable "primary_region" {
  type        = string
  description = "Primary AWS region."
}

variable "dr_region" {
  type        = string
  description = "Disaster recovery AWS region used for DynamoDB replica metadata and documentation."
}

variable "primary_azs" {
  type        = list(string)
  description = "Primary region AZs."
}

variable "route53_zone_id" {
  type        = string
  description = "Public hosted zone ID for the platform domain."
  default     = null
}

variable "platform_domain_name" {
  type        = string
  description = "Public DNS name exposed by CloudFront. Set null to use CloudFront default domain."
  default     = null
}

variable "hub_vpc_cidr" {
  type = string
}

variable "hub_public_subnet_cidrs" {
  type = list(string)
}

variable "hub_private_subnet_cidrs" {
  type = list(string)
}

variable "hub_endpoint_subnet_cidrs" {
  type = list(string)
}

variable "prod_vpc_cidr" {
  type = string
}

variable "prod_public_subnet_cidrs" {
  type = list(string)
}

variable "prod_private_subnet_cidrs" {
  type = list(string)
}

variable "ecr_repositories" {
  type    = list(string)
  default = ["app", "ml-inference", "platform-jobs"]
}

variable "secret_names" {
  type    = list(string)
  default = ["db/master", "jwt/signing", "api/external"]
}

variable "ssm_parameters" {
  type        = map(string)
  description = "Plain-text bootstrap parameters."
  default     = {}
}

variable "db_name" {
  type    = string
  default = "platform"
}

variable "db_username" {
  type    = string
  default = "platform_admin"
}

variable "dr_data_bucket_arn" {
  type        = string
  description = "Optional DR bucket ARN exported by envs/dr. Set to enable S3 replication from prod to DR."
  default     = null
}

variable "enable_s3_replication" {
  type        = bool
  description = "Enable S3 replication from the primary data bucket to the DR bucket. Requires dr_data_bucket_arn."
  default     = false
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

variable "enable_cicd" {
  type    = bool
  default = false
}

variable "network_endpoint_services" {
  type = list(string)
  default = [
    "ecr.api",
    "ecr.dkr",
    "logs",
    "secretsmanager",
    "ssm",
    "sts",
    "kms"
  ]
}
