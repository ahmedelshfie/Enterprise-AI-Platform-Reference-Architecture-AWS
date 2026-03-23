# Deployment Order

## 1. Primary shared services and baseline (`envs/prod`)
Deploy KMS, ECR, Secrets Manager, SSM, CloudTrail, Config, GuardDuty, Security Hub, the IAM permissions boundary, the hub network, the production workload platform, the primary data layer, AI/ML, and optionally edge.

Export at least these outputs for the DR stack:

- `permissions_boundary_arn`
- `primary_db_arn`
- `dr_region`

## 2. DR regional stack (`envs/dr`)
Deploy the DR spoke VPC, optional DR regional shared services/KMS, DR S3 bucket, Backup Vault, and optional RDS read replica.

Export at least this output for the prod stack if you want S3 replication managed from Terraform:

- `dr_data_bucket_arn`

## 3. Primary replication follow-up (`envs/prod`)
Update the prod variables with `dr_data_bucket_arn` and enable S3 replication from the primary bucket to the DR bucket.

DynamoDB replication is already modeled from the primary table definition.

## 4. Optional CI/CD
Deploy separate pipelines for `envs/prod` and `envs/dr` once your backend and approval flow are finalized.
