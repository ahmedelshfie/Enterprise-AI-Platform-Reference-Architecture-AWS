output "vpc_id" {
  value = aws_vpc.this.id
}

output "private_subnet_ids" {
  value = values(aws_subnet.private)[*].id
}

output "application_security_group_id" {
  value = aws_security_group.application.id
}

output "lambda_security_group_id" {
  value = aws_security_group.lambda.id
}

output "lambda_function_arn" {
  value = try(aws_lambda_function.ingress[0].arn, null)
}

output "api_gateway_url" {
  value = try(aws_apigatewayv2_stage.prod[0].invoke_url, null)
}

output "api_gateway_domain_name" {
  value = try(trimprefix(aws_apigatewayv2_api.http[0].api_endpoint, "https://"), null)
}

output "api_gateway_stage_name" {
  value = try(aws_apigatewayv2_stage.prod[0].name, null)
}

output "ecs_cluster_name" {
  value = try(aws_ecs_cluster.this[0].name, null)
}

output "eks_cluster_name" {
  value = try(aws_eks_cluster.this[0].name, null)
}
