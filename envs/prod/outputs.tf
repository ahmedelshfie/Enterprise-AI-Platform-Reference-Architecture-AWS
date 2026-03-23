output "cloudfront_domain_name" {
  value = module.edge.cloudfront_domain_name
}

output "platform_url" {
  value = module.edge.platform_url
}

output "api_gateway_url" {
  value = module.prod_workload.api_gateway_url
}

output "prod_vpc_id" {
  value = module.prod_workload.vpc_id
}

output "data_bucket" {
  value = module.data_layer.data_bucket_id
}

output "data_bucket_arn" {
  value = module.data_layer.data_bucket_arn
}

output "primary_db_arn" {
  value = module.data_layer.rds_instance_arn
}

output "permissions_boundary_arn" {
  value = module.security_baseline.permissions_boundary_arn
}

output "transit_gateway_id" {
  value = module.network_hub.transit_gateway_id
}

output "ecr_repository_urls" {
  value = module.shared_services.ecr_repository_urls
}

output "sagemaker_domain_id" {
  value = module.ai_ml.sagemaker_domain_id
}

output "dr_region" {
  value = var.dr_region
}
