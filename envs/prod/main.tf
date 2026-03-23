module "shared_services" {
  source = "../../modules/shared_services"

  name             = "${var.project_name}-${var.environment}"
  ecr_repositories = var.ecr_repositories
  secret_names     = var.secret_names
  ssm_parameters   = var.ssm_parameters
}

module "security_baseline" {
  source = "../../modules/security_baseline"

  name                     = "${var.project_name}-${var.environment}"
  create_organization      = false
  enable_config_aggregator = false
}

module "network_hub" {
  source = "../../modules/network_hub"

  name                  = "${var.project_name}-${var.environment}-hub"
  region                = var.primary_region
  azs                   = var.primary_azs
  vpc_cidr              = var.hub_vpc_cidr
  public_subnet_cidrs   = var.hub_public_subnet_cidrs
  private_subnet_cidrs  = var.hub_private_subnet_cidrs
  endpoint_subnet_cidrs = var.hub_endpoint_subnet_cidrs
  private_hosted_zone   = "internal.${var.project_name}.local"
  interface_endpoints   = var.network_endpoint_services
}

module "prod_workload" {
  source = "../../modules/workload_platform"

  name                     = "${var.project_name}-${var.environment}"
  primary_region           = var.primary_region
  azs                      = var.primary_azs
  vpc_cidr                 = var.prod_vpc_cidr
  public_subnet_cidrs      = var.prod_public_subnet_cidrs
  private_subnet_cidrs     = var.prod_private_subnet_cidrs
  attach_to_tgw            = true
  tgw_id                   = module.network_hub.transit_gateway_id
  ecr_repository_url       = lookup(module.shared_services.ecr_repository_urls, "app", null)
  permissions_boundary_arn = module.security_baseline.permissions_boundary_arn
  create_api_gateway       = true
  create_ecs               = true
  create_eks               = true
  create_lambda            = true
}

module "data_layer" {
  source = "../../modules/data_layer"

  name               = "${var.project_name}-${var.environment}"
  vpc_id             = module.prod_workload.vpc_id
  private_subnet_ids = module.prod_workload.private_subnet_ids
  client_sg_ids      = [module.prod_workload.application_security_group_id, module.prod_workload.lambda_security_group_id]
  db_name            = var.db_name
  db_username        = var.db_username
  dr_region          = var.dr_region
  enable_dr_replica  = true
}

module "s3_replication" {
  source = "../../modules/s3_replication"
  count  = var.enable_s3_replication && var.dr_data_bucket_arn != null ? 1 : 0

  name                   = "${var.project_name}-${var.environment}"
  source_bucket_id       = module.data_layer.data_bucket_id
  source_bucket_arn      = module.data_layer.data_bucket_arn
  destination_bucket_arn = var.dr_data_bucket_arn
}

module "ai_ml" {
  source = "../../modules/ai_ml"

  name                     = "${var.project_name}-${var.environment}"
  vpc_id                   = module.prod_workload.vpc_id
  private_subnet_ids       = module.prod_workload.private_subnet_ids
  kms_key_arn              = module.shared_services.kms_key_arn
  permissions_boundary_arn = module.security_baseline.permissions_boundary_arn
}

module "edge" {
  source = "../../modules/edge"

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  name                    = "${var.project_name}-${var.environment}"
  api_gateway_domain_name = module.prod_workload.api_gateway_domain_name
  api_gateway_stage_name  = module.prod_workload.api_gateway_stage_name
  domain_name             = var.platform_domain_name
  route53_zone_id         = var.route53_zone_id
}

module "cicd_iac" {
  source = "../../modules/cicd_iac"

  count = var.enable_cicd ? 1 : 0

  name                  = "${var.project_name}-${var.environment}"
  github_connection_arn = var.github_connection_arn
  github_repository_id  = var.github_repository_id
  github_branch         = var.github_branch
  terraform_directory   = "envs/prod"
}
