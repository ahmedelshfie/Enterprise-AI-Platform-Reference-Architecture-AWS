output "hub_vpc_id" {
  description = "ID of the Hub VPC"
  value       = module.networking.hub_vpc_id
}

output "production_vpc_id" {
  description = "ID of the Production VPC"
  value       = module.networking.production_vpc_id
}

output "transit_gateway_id" {
  description = "ID of the Transit Gateway"
  value       = module.networking.transit_gateway_id
}

output "eks_cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = module.compute.eks_cluster_endpoint
  sensitive   = true
}

output "eks_cluster_name" {
  description = "EKS cluster name"
  value       = module.compute.eks_cluster_name
}

output "rds_endpoint" {
  description = "RDS endpoint"
  value       = module.database.rds_endpoint
  sensitive   = true
}

output "dynamodb_table_name" {
  description = "DynamoDB table name"
  value       = module.database.dynamodb_table_name
}

output "s3_bucket_name" {
  description = "S3 bucket name"
  value       = module.database.s3_bucket_name
}

output "cloudfront_domain" {
  description = "CloudFront distribution domain"
  value       = module.security.cloudfront_domain
}

output "api_gateway_url" {
  description = "API Gateway URL"
  value       = module.security.api_gateway_url
}

output "security_hub_arn" {
  description = "Security Hub ARN"
  value       = module.security.security_hub_arn
}

output "codepipeline_name" {
  description = "CodePipeline name"
  value       = module.cicd.codepipeline_name
}

output "dr_vpc_id" {
  description = "DR Region VPC ID"
  value       = var.enable_dr ? module.dr_region[0].dr_vpc_id : null
}

output "dr_rds_endpoint" {
  description = "DR Region RDS endpoint"
  value       = var.enable_dr ? module.dr_region[0].dr_rds_endpoint : null
  sensitive   = true
}