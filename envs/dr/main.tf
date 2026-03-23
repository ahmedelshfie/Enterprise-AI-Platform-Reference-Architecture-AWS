locals {
  dr_bucket_name_effective = var.dr_bucket_name != null ? var.dr_bucket_name : "${var.project_name}-${var.environment}-${var.dr_region}-dr-data-${data.aws_caller_identity.current.account_id}"
}

data "aws_caller_identity" "current" {}

module "dr_shared_services" {
  source = "../../modules/shared_services"
  count  = var.create_dr_shared_kms || var.enable_dr_shared_ecr ? 1 : 0

  name             = "${var.project_name}-${var.environment}"
  ecr_repositories = var.enable_dr_shared_ecr ? var.ecr_repositories : []
  secret_names     = []
  ssm_parameters   = {}
}

module "dr_workload" {
  source = "../../modules/workload_platform"

  name                     = "${var.project_name}-${var.environment}"
  azs                      = var.dr_azs
  primary_region           = "us-east-1"
  vpc_cidr                 = var.dr_vpc_cidr
  public_subnet_cidrs      = var.dr_public_subnet_cidrs
  private_subnet_cidrs     = var.dr_private_subnet_cidrs
  attach_to_tgw            = false
  ecr_repository_url       = var.enable_dr_shared_ecr && length(module.dr_shared_services) > 0 ? lookup(module.dr_shared_services[0].ecr_repository_urls, "app", null) : var.ecr_repository_url
  permissions_boundary_arn = var.permissions_boundary_arn
  create_api_gateway       = false
  create_ecs               = true
  create_eks               = true
  create_lambda            = true
}

module "dr_data" {
  source = "../../modules/dr_data"

  name               = "${var.project_name}-${var.environment}"
  vpc_id             = module.dr_workload.vpc_id
  private_subnet_ids = module.dr_workload.private_subnet_ids
  client_sg_ids      = [module.dr_workload.application_security_group_id, module.dr_workload.lambda_security_group_id]
  bucket_name        = local.dr_bucket_name_effective
  primary_db_arn     = var.primary_db_arn
  create_rds_replica = var.create_rds_dr_replica
  kms_key_arn        = var.create_dr_shared_kms && length(module.dr_shared_services) > 0 ? module.dr_shared_services[0].kms_key_arn : null
}

module "cicd_iac" {
  source = "../../modules/cicd_iac"

  count = var.enable_cicd ? 1 : 0

  name                  = "${var.project_name}-${var.environment}"
  github_connection_arn = var.github_connection_arn
  github_repository_id  = var.github_repository_id
  github_branch         = var.github_branch
  terraform_directory   = "envs/dr"
}


