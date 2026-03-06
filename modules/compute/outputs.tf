output "eks_cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = aws_eks_cluster.main.endpoint
  sensitive   = true
}

output "eks_cluster_name" {
  description = "EKS cluster name"
  value       = aws_eks_cluster.main.name
}

output "eks_cluster_arn" {
  description = "EKS cluster ARN"
  value       = aws_eks_cluster.main.arn
}

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = aws_ecs_cluster.main.name
}

output "ecs_cluster_arn" {
  description = "ECS cluster ARN"
  value       = aws_ecs_cluster.main.arn
}

output "lambda_function_arn" {
  description = "Lambda function ARN"
  value       = aws_lambda_function.api.arn
}

output "lambda_function_name" {
  description = "Lambda function name"
  value       = aws_lambda_function.api.function_name
}

output "api_lambda_arn" {
  description = "API Lambda ARN"
  value       = aws_lambda_function.api.invoke_arn
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = aws_lb.ecs.dns_name
}

output "alb_arn" {
  description = "ALB ARN"
  value       = aws_lb.ecs.arn
}

# ✅ ADDED: Missing ECS security group ID output
output "ecs_security_group_id" {
  description = "ECS service security group ID"
  value       = aws_security_group.ecs_service.id
}

output "ecs_service_name" {
  description = "ECS service name"
  value       = aws_ecs_service.main.name
}

output "eks_fargate_profile_name" {
  description = "EKS Fargate profile name"
  value       = aws_eks_fargate_profile.main.fargate_profile_name
}