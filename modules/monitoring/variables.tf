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

variable "enable_monitoring" {
  description = "Enable monitoring"
  type        = bool
}

variable "alert_email" {
  description = "Email for alerts"
  type        = string
  default     = ""
}

variable "cleanup_lambda_arn" {
  description = "Cleanup Lambda ARN"
  type        = string
  default     = ""
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
}