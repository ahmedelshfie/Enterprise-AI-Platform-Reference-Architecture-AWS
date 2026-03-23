output "permissions_boundary_arn" {
  value = aws_iam_policy.permissions_boundary.arn
}

output "config_bucket_name" {
  value = aws_s3_bucket.config.id
}

output "cloudtrail_bucket_name" {
  value = aws_s3_bucket.cloudtrail.id
}
