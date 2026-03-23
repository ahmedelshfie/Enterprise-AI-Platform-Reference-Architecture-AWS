variable "name" {
  type = string
}

variable "ecr_repositories" {
  type = list(string)
}

variable "secret_names" {
  type = list(string)
}

variable "ssm_parameters" {
  type    = map(string)
  default = {}
}

variable "tags" {
  type    = map(string)
  default = {}
}
