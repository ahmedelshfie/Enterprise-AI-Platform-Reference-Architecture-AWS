locals {
  tags = merge(var.tags, { Layer = "dr-data" })
}

resource "aws_s3_bucket" "dr" {
  bucket = var.bucket_name
  tags   = local.tags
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
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "dr" {
  bucket                  = aws_s3_bucket.dr.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_backup_vault" "this" {
  name        = "${var.name}-backup-vault"
  kms_key_arn = var.kms_key_arn
  tags        = local.tags
}

resource "aws_security_group" "rds" {
  count = var.create_rds_replica && var.primary_db_arn != null ? 1 : 0

  name        = "${var.name}-rds-dr"
  description = "RDS DR access"
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = var.client_sg_ids
    content {
      from_port       = 5432
      to_port         = 5432
      protocol        = "tcp"
      security_groups = [ingress.value]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = local.tags
}

resource "aws_db_subnet_group" "this" {
  count = var.create_rds_replica && var.primary_db_arn != null ? 1 : 0

  name       = "${var.name}-db-dr"
  subnet_ids = var.private_subnet_ids
  tags       = local.tags
}

resource "aws_db_instance" "replica" {
  count = var.create_rds_replica && var.primary_db_arn != null ? 1 : 0

  identifier                 = "${var.name}-postgres-dr"
  replicate_source_db        = var.primary_db_arn
  instance_class             = var.db_instance_class
  db_subnet_group_name       = aws_db_subnet_group.this[0].name
  vpc_security_group_ids     = [aws_security_group.rds[0].id]
  publicly_accessible        = false
  skip_final_snapshot        = var.environment == "prod" ? false : true
  storage_encrypted          = true
  kms_key_id                 = var.kms_key_arn
  auto_minor_version_upgrade = true
  deletion_protection        = var.environment == "prod" ? true : false

  tags = local.tags
}
