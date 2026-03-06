output "dr_vpc_id" {
  description = "DR VPC ID"
  value       = aws_vpc.dr.id
}

output "dr_vpc_arn" {
  description = "DR VPC ARN"
  value       = aws_vpc.dr.arn
}

output "dr_private_subnet_ids" {
  description = "DR private subnet IDs"
  value       = aws_subnet.dr_private[*].id
}

output "dr_public_subnet_ids" {
  description = "DR public subnet IDs"
  value       = aws_subnet.dr_public[*].id
}

output "dr_rds_endpoint" {
  description = "DR RDS endpoint"
  value       = aws_db_instance.dr.endpoint
  sensitive   = true
}

output "dr_rds_arn" {
  description = "DR RDS ARN"
  value       = aws_db_instance.dr.arn
}

output "dr_s3_bucket_name" {
  description = "DR S3 bucket name"
  value       = aws_s3_bucket.dr.id
}

output "dr_s3_bucket_arn" {
  description = "DR S3 bucket ARN"
  value       = aws_s3_bucket.dr.arn
}

output "dr_ecs_cluster_name" {
  description = "DR ECS cluster name"
  value       = aws_ecs_cluster.dr.name
}

output "dr_lambda_function_arn" {
  description = "DR Lambda function ARN"
  value       = aws_lambda_function.dr_api.arn
}