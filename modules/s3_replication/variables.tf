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

variable "tags" {
  type    = map(string)
  default = {}
}
