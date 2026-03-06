# Uncomment and configure for remote state storage
# terraform {
#   backend "s3" {
#     bucket         = "terraform-state-bucket-your-account"
#     key            = "enterprise-architecture/terraform.tfstate"
#     region         = "us-east-1"
#     encrypt        = true
#     dynamodb_table = "terraform-locks"
#   }
# }