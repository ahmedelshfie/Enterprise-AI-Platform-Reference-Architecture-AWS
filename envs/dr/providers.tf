provider "aws" {
  region = var.dr_region

  default_tags {
    tags = local.common_tags
  }
}

locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    RegionRole  = "dr"
  }
}
