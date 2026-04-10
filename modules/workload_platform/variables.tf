variable "name" {
  type = string
}

variable "azs" {
  type = list(string)
}

variable "vpc_cidr" {
  type = string
}

variable "public_subnet_cidrs" {
  type = list(string)
}

variable "private_subnet_cidrs" {
  type = list(string)
}

variable "attach_to_tgw" {
  type    = bool
  default = false
}

variable "tgw_id" {
  type    = string
  default = null
}

variable "create_api_gateway" {
  type    = bool
  default = true
}

variable "create_ecs" {
  type    = bool
  default = true
}

variable "create_eks" {
  type    = bool
  default = true
}

variable "create_lambda" {
  type    = bool
  default = true
}

variable "ecr_repository_url" {
  type    = string
  default = null
}

variable "ecr_image_digest" {
  description = "Specific image digest for container immutability (e.g., sha256:abc123...). If null, uses :latest tag."
  type        = string
  default     = null
}

variable "permissions_boundary_arn" {
  type    = string
  default = null
}

variable "ecs_cpu" {
  type    = number
  default = 512
}

variable "ecs_memory" {
  type    = number
  default = 1024
}

variable "eks_desired_size" {
  type    = number
  default = 2
}

variable "eks_min_size" {
  type    = number
  default = 1
}

variable "eks_max_size" {
  type    = number
  default = 3
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "primary_region" {
  type = string
}

variable "eks_use_spot_instances" {
  description = "Use spot instances for EKS node group to reduce costs. Recommended for non-production workloads."
  type        = bool
  default     = false
}
