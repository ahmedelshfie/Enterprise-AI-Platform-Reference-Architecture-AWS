# Diagram to Terraform Mapping

| Diagram area | Terraform module / env | Notes |
|---|---|---|
| Route 53 + CloudFront + WAF | `modules/edge` via `envs/prod` | CloudFront origin points to API Gateway |
| API Gateway | `modules/workload_platform` via `envs/prod` | HTTP API integrated with Lambda |
| Hub VPC shared services | `modules/network_hub` via `envs/prod` | Includes TGW, firewall, PHZ, and endpoints |
| IAM / Roles & Boundaries | `modules/security_baseline` via `envs/prod` | Includes a reusable permissions boundary |
| Organizations / SCPs | `modules/security_baseline` via `envs/prod` | Sample SCPs included as optional baseline |
| AWS Config / GuardDuty / Security Hub | `modules/security_baseline` via `envs/prod` | Core governance services |
| ECR / Secrets Manager / KMS / SSM | `modules/shared_services` via `envs/prod` | Shared platform services in the primary region |
| SageMaker / Model storage / Bedrock | `modules/ai_ml` via `envs/prod` | Bedrock access modeled via IAM and parameters |
| ECS / Lambda / EKS (primary) | `modules/workload_platform` via `envs/prod` | Primary production compute platform |
| ElastiCache / S3 / RDS / DynamoDB | `modules/data_layer` via `envs/prod` | Primary region data layer |
| ECS / Lambda / EKS (DR) | `modules/workload_platform` via `envs/dr` | Recovery-side compute platform |
| DR S3 / Backup Vault / RDS replica | `modules/dr_data` via `envs/dr` | Cross-region recovery primitives |
| S3 replication | `modules/s3_replication` via `envs/prod` | Enabled after DR bucket exists |
| CodePipeline / CodeBuild | `modules/cicd_iac` via `envs/prod` or `envs/dr` | One pipeline per environment is recommended |
