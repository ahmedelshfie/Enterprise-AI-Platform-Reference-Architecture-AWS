# Assumptions

- One AWS account is used for the platform shown in the diagram.
- The platform has one primary region and one DR region.
- The production spoke VPC and DR spoke VPC are separate from the hub/shared-services VPC.
- Route 53 public hosted zone already exists, or you provide the hosted zone ID.
- CloudFront fronts API Gateway, which routes to a Lambda entrypoint by default. EKS and ECS are provisioned for internal services and future expansion.
- The data layer lives in the primary workload VPC for simplicity and reduced latency.
- S3 cross-region replication is enabled from the primary bucket to the DR bucket after both stacks exist.
- DynamoDB DR is modeled through a replica in the DR region created from the primary stack.
- RDS DR is optional and modeled as a cross-region read replica created from the DR stack.
- IAM Identity Center and organization-level delegated admin patterns are left as extension points because enterprise implementations vary.
- Shared IAM/security controls are provisioned from the primary environment and consumed by the DR environment through variables or remote state.
