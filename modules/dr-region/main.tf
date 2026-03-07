# DR VPC
resource "aws_vpc" "dr" {
  cidr_block           = var.dr_vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-dr-vpc"
    Type = "DR"
  })
}

# DR Public Subnets
resource "aws_subnet" "dr_public" {
  count                   = length(var.dr_availability_zones)
  vpc_id                  = aws_vpc.dr.id
  cidr_block              = cidrsubnet(var.dr_vpc_cidr, 8, count.index)
  availability_zone       = var.dr_availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-dr-public-${count.index + 1}"
  })
}

# DR Private Subnets
resource "aws_subnet" "dr_private" {
  count             = length(var.dr_availability_zones)
  vpc_id            = aws_vpc.dr.id
  cidr_block        = cidrsubnet(var.dr_vpc_cidr, 8, count.index + 10)
  availability_zone = var.dr_availability_zones[count.index]

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-dr-private-${count.index + 1}"
  })
}

# DR Internet Gateway
resource "aws_internet_gateway" "dr" {
  vpc_id = aws_vpc.dr.id

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-dr-igw"
  })
}

# DR Route Tables
resource "aws_route_table" "dr_public" {
  vpc_id = aws_vpc.dr.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.dr.id
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-dr-public-rt"
  })
}

resource "aws_route_table_association" "dr_public" {
  count          = length(var.dr_availability_zones)
  subnet_id      = aws_subnet.dr_public[count.index].id
  route_table_id = aws_route_table.dr_public.id
}

# DR RDS Read Replica
resource "aws_db_instance" "dr" {
  identifier          = "${var.project_name}-dr-db"
  replicate_source_db = var.primary_rds_identifier

  instance_class      = "db.t3.medium"
  publicly_accessible = false
  skip_final_snapshot = true

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-dr-db"
  })
}

# DR S3 Bucket for Replication
resource "aws_s3_bucket" "dr" {
  bucket = "${var.project_name}-dr-${var.name_suffix}-bucket"

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-dr-s3"
  })
}

resource "aws_s3_bucket_versioning" "dr" {
  bucket = aws_s3_bucket.dr.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "dr" {
  bucket = aws_s3_bucket.dr.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.dr_s3.arn
      sse_algorithm     = "aws:kms"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "dr" {
  bucket = aws_s3_bucket.dr.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "dr" {
  bucket = aws_s3_bucket.dr.id

  rule {
    id     = "intelligent_tiering_rule"
    status = "Enabled"

    transition {
      days          = 30
      storage_class = "INTELLIGENT_TIERING"
    }

    filter {
      object_size_greater_than = 131072 # 128KB in bytes
    }
  }

  rule {
    id     = "abort_incomplete_multipart_upload"
    status = "Enabled"

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

# DR S3 KMS Key
resource "aws_kms_key" "dr_s3" {
  description             = "KMS key for DR S3 encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-dr-s3-key"
  })
}

resource "aws_kms_alias" "dr_s3" {
  name          = "alias/${var.project_name}-dr-s3"
  target_key_id = aws_kms_key.dr_s3.key_id
}

# DR S3 Replication Configuration (receives from primary)
resource "aws_s3_bucket_replication_configuration" "dr" {
  bucket = aws_s3_bucket.dr.id
  role   = aws_iam_role.dr_s3_replication.arn

  rule {
    id     = "dr-replication-inbound"
    status = "Enabled"

    filter {
      prefix = ""
    }

    destination {
      bucket        = aws_s3_bucket.dr.arn
      storage_class = "STANDARD"

      encryption_configuration {
        replica_kms_key_id = aws_kms_key.dr_s3.arn
      }
    }
  }

  depends_on = [aws_s3_bucket_versioning.dr]
}

# DR S3 Replication IAM Role
resource "aws_iam_role" "dr_s3_replication" {
  name = "${var.project_name}-dr-s3-replication-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "s3.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-dr-s3-replication-role"
  })
}

resource "aws_iam_role_policy" "dr_s3_replication" {
  name = "${var.project_name}-dr-s3-replication-policy"
  role = aws_iam_role.dr_s3_replication.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetReplicationConfiguration",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = aws_s3_bucket.dr.arn
      },
      {
        Action = [
          "s3:ReplicateObject",
          "s3:ReplicateDelete",
          "s3:ReplicateTags"
        ]
        Effect   = "Allow"
        Resource = "${aws_s3_bucket.dr.arn}/*"
      }
    ]
  })
}

# DR ECS Cluster
resource "aws_ecs_cluster" "dr" {
  name = "${var.project_name}-dr-ecs-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-dr-ecs-cluster"
  })
}

# DR ECS Task Execution Role
resource "aws_iam_role" "dr_ecs_task_execution" {
  name = "${var.project_name}-dr-ecs-task-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-dr-ecs-task-execution-role"
  })
}

resource "aws_iam_role_policy_attachment" "dr_ecs_task_execution" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
  role       = aws_iam_role.dr_ecs_task_execution.name
}

# DR Lambda Function
resource "aws_lambda_function" "dr_api" {
  filename      = "${path.module}/lambda/api.zip"
  function_name = "${var.project_name}-dr-api-lambda"
  role          = aws_iam_role.dr_lambda.arn
  handler       = "index.handler"
  runtime       = "nodejs18.x"
  timeout       = 30
  memory_size   = 256

  vpc_config {
    subnet_ids         = aws_subnet.dr_private[*].id
    security_group_ids = [aws_security_group.dr_lambda.id]
  }

  environment {
    variables = {
      ENVIRONMENT = "${var.environment}-dr"
      PROJECT     = var.project_name
      IS_DR       = "true"
    }
  }

  tracing_config {
    mode = "Active"
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-dr-api-lambda"
  })
}

# DR Lambda IAM Role
resource "aws_iam_role" "dr_lambda" {
  name = "${var.project_name}-dr-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-dr-lambda-role"
  })
}

resource "aws_iam_role_policy_attachment" "dr_lambda_basic" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
  role       = aws_iam_role.dr_lambda.name
}

resource "aws_iam_role_policy_attachment" "dr_lambda_vpc" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
  role       = aws_iam_role.dr_lambda.name
}

# DR Lambda Security Group
resource "aws_security_group" "dr_lambda" {
  name        = "${var.project_name}-dr-lambda-sg"
  description = "Security group for DR Lambda"
  vpc_id      = aws_vpc.dr.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-dr-lambda-sg"
  })
}

# DR CloudWatch Log Group for Lambda
resource "aws_cloudwatch_log_group" "dr_lambda" {
  name              = "/aws/lambda/${var.project_name}-dr-api-lambda"
  retention_in_days = 30

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-dr-lambda-logs"
  })
}