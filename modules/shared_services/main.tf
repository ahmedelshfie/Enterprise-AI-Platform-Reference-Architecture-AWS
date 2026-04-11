locals {
  tags = merge(var.tags, { Layer = "shared-services" })
}

resource "aws_kms_key" "shared" {
  description             = "${var.name} shared services key"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  tags                    = local.tags
}

resource "aws_kms_alias" "shared" {
  name          = "alias/${var.name}-shared"
  target_key_id = aws_kms_key.shared.key_id
}

resource "aws_ecr_repository" "repos" {
  for_each = toset(var.ecr_repositories)

  name                 = each.value
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "KMS"
    kms_key         = aws_kms_key.shared.arn
  }

  tags = merge(local.tags, { Repository = each.value })
}

resource "aws_ecr_lifecycle_policy" "repos" {
  for_each = aws_ecr_repository.repos

  repository = each.value.name
  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 30 images"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = 30
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}

resource "aws_secretsmanager_secret" "secrets" {
  for_each = toset(var.secret_names)

  name                    = each.value
  kms_key_id              = aws_kms_key.shared.arn
  recovery_window_in_days = 7
  tags                    = merge(local.tags, { Secret = each.value })
}

resource "aws_ssm_parameter" "params" {
  for_each = var.ssm_parameters

  name  = each.key
  type  = "String"
  value = each.value
  tags  = local.tags
}
