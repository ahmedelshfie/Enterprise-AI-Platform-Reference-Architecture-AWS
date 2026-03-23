output "data_bucket_id" {
  value = aws_s3_bucket.data.id
}

output "data_bucket_arn" {
  value = aws_s3_bucket.data.arn
}

output "rds_instance_arn" {
  value = aws_db_instance.postgres.arn
}

output "rds_endpoint" {
  value = aws_db_instance.postgres.address
}

output "redis_endpoint" {
  value = aws_elasticache_replication_group.redis.primary_endpoint_address
}

output "rds_security_group_id" {
  value = aws_security_group.rds.id
}
