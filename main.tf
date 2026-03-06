# Random suffix for unique resource names
resource "random_id" "suffix" {
  byte_length = 4
}

locals {
  name_suffix = "${var.project_name}-${random_id.suffix.hex}"
  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Project     = var.project_name
    Owner       = var.owner
  }
}

# Networking Module
module "networking" {
  source = "./modules/networking"
  
  project_name          = var.project_name
  environment           = var.environment
  name_suffix           = local.name_suffix
  vpc_cidr              = var.vpc_cidr
  production_vpc_cidr   = var.production_vpc_cidr
  availability_zones    = var.availability_zones
  dr_availability_zones = var.dr_availability_zones
  enable_dr             = var.enable_dr
  common_tags           = local.common_tags
}

# Compute Module
module "compute" {
  source = "./modules/compute"
  
  project_name        = var.project_name
  environment         = var.environment
  name_suffix         = local.name_suffix
  vpc_id              = module.networking.production_vpc_id
  private_subnet_ids  = module.networking.production_private_subnet_ids
  public_subnet_ids   = module.networking.production_public_subnet_ids
  eks_cluster_name    = local.name_suffix
  ssl_certificate_arn = var.ssl_certificate_arn
  common_tags         = local.common_tags
  
  depends_on = [module.networking]
}

# Database Module - ✅ FIXED: ecs_security_group_id now exists
module "database" {
  source = "./modules/database"
  
  project_name              = var.project_name
  environment               = var.environment
  name_suffix               = local.name_suffix
  vpc_id                    = module.networking.production_vpc_id
  private_subnet_ids        = module.networking.production_private_subnet_ids
  compute_security_group_id = module.compute.ecs_security_group_id
  dr_region                 = var.dr_region
  enable_dr                 = var.enable_dr
  common_tags               = local.common_tags
  
  depends_on = [module.networking]
}

# Security Module
module "security" {
  source = "./modules/security"
  
  project_name             = var.project_name
  environment              = var.environment
  name_suffix              = local.name_suffix
  domain_name              = var.domain_name
  ssl_certificate_arn      = var.ssl_certificate_arn
  vpc_id                   = module.networking.production_vpc_id
  api_lambda_arn           = module.compute.api_lambda_arn
  api_lambda_function_name = module.compute.lambda_function_name
  common_tags              = local.common_tags
  
  depends_on = [module.compute]
}

# Monitoring Module
module "monitoring" {
  source = "./modules/monitoring"
  
  project_name      = var.project_name
  environment       = var.environment
  name_suffix       = local.name_suffix
  enable_monitoring = var.enable_monitoring
  common_tags       = local.common_tags
}

# CI/CD Module - ✅ FIXED: github_oauth_token variable now exists
module "cicd" {
  source = "./modules/cicd"
  
  project_name        = var.project_name
  environment         = var.environment
  name_suffix         = local.name_suffix
  github_owner        = var.github_owner
  github_repo         = var.github_repo
  github_branch       = var.github_branch
  github_oauth_token  = var.github_oauth_token
  ecr_repository_name = "${local.name_suffix}-app"
  ecs_cluster_name    = module.compute.ecs_cluster_name
  ecs_service_name    = module.compute.ecs_service_name
  common_tags         = local.common_tags
  
  depends_on = [module.compute]
}

# DR Region Module (Conditional)
module "dr_region" {
  source = "./modules/dr-region"
  count  = var.enable_dr ? 1 : 0
  
  project_name           = var.project_name
  environment            = var.environment
  name_suffix            = local.name_suffix
  dr_region              = var.dr_region
  dr_vpc_cidr            = "10.2.0.0/16"
  dr_availability_zones  = var.dr_availability_zones
  primary_rds_arn        = module.database.rds_arn
  primary_rds_identifier = module.database.rds_identifier
  primary_dynamodb_table = module.database.dynamodb_table_name
  primary_s3_bucket      = module.database.s3_bucket_name
  primary_s3_bucket_arn  = module.database.s3_bucket_arn
  primary_s3_kms_key_arn = module.database.s3_kms_key_arn
  common_tags            = local.common_tags
  
  providers = {
    aws = aws.dr_region
  }
  
  depends_on = [module.database]
}