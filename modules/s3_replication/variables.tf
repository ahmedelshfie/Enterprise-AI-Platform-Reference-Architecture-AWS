variable "name" {
  type = string
}

variable "source_bucket_id" {
  type = string
}

variable "source_bucket_arn" {
  type = string
}

variable "destination_bucket_arn" {
  type = string
}

variable "destination_storage_class" {
  description = "S3 storage class for replicated objects (e.g., STANDARD, STANDARD_IA, GLACIER). Use STANDARD_IA or GLACIER for cost optimization."
  type        = string
  default     = "STANDARD"
}

variable "tags" {
  type    = map(string)
  default = {}
}
