output "hub_vpc_id" {
  description = "ID of the Hub VPC"
  value       = aws_vpc.hub.id
}

output "production_vpc_id" {
  description = "ID of the Production VPC"
  value       = aws_vpc.production.id
}

output "hub_private_subnet_ids" {
  description = "IDs of Hub private subnets"
  value       = aws_subnet.hub_private[*].id
}

output "hub_public_subnet_ids" {
  description = "IDs of Hub public subnets"
  value       = aws_subnet.hub_public[*].id
}

output "production_private_subnet_ids" {
  description = "IDs of Production private subnets"
  value       = aws_subnet.production_private[*].id
}

output "production_public_subnet_ids" {
  description = "IDs of Production public subnets"
  value       = aws_subnet.production_public[*].id
}

output "transit_gateway_id" {
  description = "ID of the Transit Gateway"
  value       = aws_ec2_transit_gateway.main.id
}

output "transit_gateway_arn" {
  description = "ARN of the Transit Gateway"
  value       = aws_ec2_transit_gateway.main.arn
}

output "network_firewall_arn" {
  description = "ARN of the Network Firewall"
  value       = aws_networkfirewall_firewall.hub.arn
}

output "private_hosted_zone_id" {
  description = "ID of the Private Hosted Zone"
  value       = aws_route53_zone.private.zone_id
}

output "private_hosted_zone_name" {
  description = "Name of the Private Hosted Zone"
  value       = aws_route53_zone.private.name
}

output "kms_key_arn" {
  description = "ARN of the main KMS key"
  value       = aws_kms_key.main.arn
}

output "secrets_kms_key_arn" {
  description = "ARN of the secrets KMS key"
  value       = aws_kms_key.secrets.arn
}