output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.this.domain_name
}

output "platform_url" {
  value = var.domain_name != null ? "https://${var.domain_name}" : "https://${aws_cloudfront_distribution.this.domain_name}"
}
