project_name = "enterprise-ai-platform"

environment = "prod"

primary_region = "us-east-1"
dr_region      = "us-west-2"

primary_azs = [
  "us-east-1a",
  "us-east-1b"
]

# Optional DNS (leave null if not using Route53 custom domain)
route53_zone_id      = null
platform_domain_name = null

# HUB NETWORK
hub_vpc_cidr = "10.0.0.0/16"

hub_public_subnet_cidrs = [
  "10.0.1.0/24",
  "10.0.2.0/24"
]

hub_private_subnet_cidrs = [
  "10.0.11.0/24",
  "10.0.12.0/24"
]

hub_endpoint_subnet_cidrs = [
  "10.0.21.0/24",
  "10.0.22.0/24"
]

# PROD WORKLOAD NETWORK
prod_vpc_cidr = "10.1.0.0/16"

prod_public_subnet_cidrs = [
  "10.1.1.0/24",
  "10.1.2.0/24"
]

prod_private_subnet_cidrs = [
  "10.1.11.0/24",
  "10.1.12.0/24"
]

# CONTAINER REPOSITORIES
ecr_repositories = [
  "app",
  "ml-inference",
  "platform-jobs"
]

# SECRETS
secret_names = [
  "db/master",
  "jwt/signing",
  "api/external"
]

# OPTIONAL SSM PARAMETERS
ssm_parameters = {}

# DATABASE
db_name     = "platform"
db_username = "platform_admin"

# DR REPLICATION
dr_data_bucket_arn    = null
enable_s3_replication = false

# CICD
github_connection_arn = null
github_repository_id  = null
github_branch         = "main"
enable_cicd           = false

# VPC ENDPOINT SERVICES
network_endpoint_services = [
  "ecr.api",
  "ecr.dkr",
  "logs",
  "secretsmanager",
  "ssm",
  "sts",
  "kms"
]