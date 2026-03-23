project_name = "enterprise-ai-platform-dr"

environment = "dr"

primary_region = "us-east-1"
dr_region      = "us-west-2"

primary_azs = [
  "us-east-1a",
  "us-east-1b"
]

dr_azs = [
  "us-west-2a",
  "us-west-2b"
]

hub_vpc_cidr = "10.10.0.0/16"

hub_public_subnet_cidrs = [
  "10.10.1.0/24",
  "10.10.2.0/24"
]

hub_private_subnet_cidrs = [
  "10.10.11.0/24",
  "10.10.12.0/24"
]

hub_endpoint_subnet_cidrs = [
  "10.10.21.0/24",
  "10.10.22.0/24"
]

dr_vpc_cidr = "10.20.0.0/16"

dr_public_subnet_cidrs = [
  "10.20.1.0/24",
  "10.20.2.0/24"
]

dr_private_subnet_cidrs = [
  "10.20.11.0/24",
  "10.20.12.0/24"
]

ecr_repository_url = "123456789012.dkr.ecr.us-east-1.amazonaws.com/app"