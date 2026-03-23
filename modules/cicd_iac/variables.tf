variable "name" {
  type = string
}

variable "github_connection_arn" {
  type = string
}

variable "github_repository_id" {
  type = string
}

variable "github_branch" {
  type    = string
  default = "main"
}

variable "terraform_directory" {
  type    = string
  default = "envs/prod"
}

variable "tags" {
  type    = map(string)
  default = {}
}
