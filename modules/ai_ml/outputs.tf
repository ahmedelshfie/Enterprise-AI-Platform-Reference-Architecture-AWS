output "model_bucket_id" {
  value = aws_s3_bucket.models.id
}

output "sagemaker_domain_id" {
  value = aws_sagemaker_domain.this.id
}

output "sagemaker_execution_role_arn" {
  value = aws_iam_role.sagemaker.arn
}
