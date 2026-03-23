output "dr_vpc_id" {
  value = module.dr_workload.vpc_id
}

output "dr_data_bucket" {
  value = module.dr_data.dr_bucket_id
}

output "dr_data_bucket_arn" {
  value = module.dr_data.dr_bucket_arn
}

output "backup_vault_name" {
  value = module.dr_data.backup_vault_name
}

output "dr_rds_replica_arn" {
  value = module.dr_data.rds_replica_arn
}

output "dr_kms_key_arn" {
  value = try(module.dr_shared_services[0].kms_key_arn, null)
}
