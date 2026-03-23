output "dr_bucket_id" {
  value = aws_s3_bucket.dr.id
}

output "dr_bucket_arn" {
  value = aws_s3_bucket.dr.arn
}

output "backup_vault_name" {
  value = aws_backup_vault.this.name
}

output "rds_replica_arn" {
  value = try(aws_db_instance.replica[0].arn, null)
}
