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

variable "domain_name" {
  description = "Domain name"
  type        = string
}

variable "ssl_certificate_arn" {
  description = "SSL certificate ARN"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "api_lambda_arn" {
  description = "API Lambda ARN"
  type        = string
}

variable "api_lambda_function_name" {
  description = "API Lambda function name"
  type        = string
  default     = ""
}

variable "cloudfront_origin_verify_token" {
  description = "CloudFront origin verify token"
  type        = string
  default     = "secret-token"
}

variable "cloudfront_lambda_arn" {
  description = "CloudFront Lambda ARN"
  type        = string
  default     = ""
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
}