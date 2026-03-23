output "vpc_id" {
  value = aws_vpc.this.id
}

output "transit_gateway_id" {
  value = aws_ec2_transit_gateway.this.id
}

output "private_hosted_zone_id" {
  value = aws_route53_zone.private.zone_id
}

output "endpoint_security_group_id" {
  value = aws_security_group.vpce.id
}
