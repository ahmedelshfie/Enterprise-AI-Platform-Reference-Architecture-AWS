# Hub VPC (Shared Services)
resource "aws_vpc" "hub" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-hub-vpc"
    Type = "Hub"
  })
}

# Hub Public Subnets
resource "aws_subnet" "hub_public" {
  count                   = length(var.availability_zones)
  vpc_id                  = aws_vpc.hub.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-hub-public-${count.index + 1}"
    Type = "Public"
  })
}

# Hub Private Subnets
resource "aws_subnet" "hub_private" {
  count             = length(var.availability_zones)
  vpc_id            = aws_vpc.hub.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index + 10)
  availability_zone = var.availability_zones[count.index]
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-hub-private-${count.index + 1}"
    Type = "Private"
  })
}

# Hub NAT Gateways
resource "aws_eip" "hub_nat" {
  count  = length(var.availability_zones)
  domain = "vpc"
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-hub-nat-${count.index + 1}"
  })
}

resource "aws_nat_gateway" "hub" {
  count         = length(var.availability_zones)
  allocation_id = aws_eip.hub_nat[count.index].id
  subnet_id     = aws_subnet.hub_public[count.index].id
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-hub-nat-${count.index + 1}"
  })
  
  depends_on = [aws_internet_gateway.hub]
}

# Hub Internet Gateway
resource "aws_internet_gateway" "hub" {
  vpc_id = aws_vpc.hub.id
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-hub-igw"
  })
}

# Hub Route Tables
resource "aws_route_table" "hub_public" {
  vpc_id = aws_vpc.hub.id
  
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.hub.id
  }
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-hub-public-rt"
  })
}

resource "aws_route_table" "hub_private" {
  count  = length(var.availability_zones)
  vpc_id = aws_vpc.hub.id
  
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.hub[count.index].id
  }
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-hub-private-rt-${count.index + 1}"
  })
}

# Hub Route Table Associations
resource "aws_route_table_association" "hub_public" {
  count          = length(var.availability_zones)
  subnet_id      = aws_subnet.hub_public[count.index].id
  route_table_id = aws_route_table.hub_public.id
}

resource "aws_route_table_association" "hub_private" {
  count          = length(var.availability_zones)
  subnet_id      = aws_subnet.hub_private[count.index].id
  route_table_id = aws_route_table.hub_private[count.index].id
}

# Production VPC (Application)
resource "aws_vpc" "production" {
  cidr_block           = var.production_vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-production-vpc"
    Type = "Spoke"
  })
}

# Production Public Subnets
resource "aws_subnet" "production_public" {
  count                   = length(var.availability_zones)
  vpc_id                  = aws_vpc.production.id
  cidr_block              = cidrsubnet(var.production_vpc_cidr, 8, count.index)
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-prod-public-${count.index + 1}"
    Type = "Public"
  })
}

# Production Private Subnets
resource "aws_subnet" "production_private" {
  count             = length(var.availability_zones)
  vpc_id            = aws_vpc.production.id
  cidr_block        = cidrsubnet(var.production_vpc_cidr, 8, count.index + 10)
  availability_zone = var.availability_zones[count.index]
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-prod-private-${count.index + 1}"
    Type = "Private"
  })
}

# Production NAT Gateways
resource "aws_eip" "production_nat" {
  count  = length(var.availability_zones)
  domain = "vpc"
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-prod-nat-${count.index + 1}"
  })
}

resource "aws_nat_gateway" "production" {
  count         = length(var.availability_zones)
  allocation_id = aws_eip.production_nat[count.index].id
  subnet_id     = aws_subnet.production_public[count.index].id
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-prod-nat-${count.index + 1}"
  })
  
  depends_on = [aws_internet_gateway.production]
}

# Production Internet Gateway
resource "aws_internet_gateway" "production" {
  vpc_id = aws_vpc.production.id
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-prod-igw"
  })
}

# Production Route Tables
resource "aws_route_table" "production_public" {
  vpc_id = aws_vpc.production.id
  
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.production.id
  }
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-prod-public-rt"
  })
}

resource "aws_route_table" "production_private" {
  count  = length(var.availability_zones)
  vpc_id = aws_vpc.production.id
  
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.production[count.index].id
  }
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-prod-private-rt-${count.index + 1}"
  })
}

# Production Route Table Associations
resource "aws_route_table_association" "production_public" {
  count          = length(var.availability_zones)
  subnet_id      = aws_subnet.production_public[count.index].id
  route_table_id = aws_route_table.production_public.id
}

resource "aws_route_table_association" "production_private" {
  count          = length(var.availability_zones)
  subnet_id      = aws_subnet.production_private[count.index].id
  route_table_id = aws_route_table.production_private[count.index].id
}

# Transit Gateway
resource "aws_ec2_transit_gateway" "main" {
  description                     = "Transit Gateway for ${var.project_name}"
  auto_accept_shared_attachments  = "enable"
  default_route_table_association = "enable"
  default_route_table_propagation = "enable"
  dns_support                     = "enable"
  vpn_ecmp_support                = "enable"
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-transit-gateway"
  })
}

# Transit Gateway VPC Attachments
resource "aws_ec2_transit_gateway_vpc_attachment" "hub" {
  subnet_ids         = aws_subnet.hub_private[*].id
  transit_gateway_id = aws_ec2_transit_gateway.main.id
  vpc_id             = aws_vpc.hub.id
  dns_support        = "enable"
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-tgw-hub-attachment"
  })
}

resource "aws_ec2_transit_gateway_vpc_attachment" "production" {
  subnet_ids         = aws_subnet.production_private[*].id
  transit_gateway_id = aws_ec2_transit_gateway.main.id
  vpc_id             = aws_vpc.production.id
  dns_support        = "enable"
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-tgw-production-attachment"
  })
}

# Transit Gateway Route Tables
resource "aws_ec2_transit_gateway_route_table" "main" {
  transit_gateway_id = aws_ec2_transit_gateway.main.id
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-tgw-main-rt"
  })
}

# Network Firewall (Hub VPC)
resource "aws_networkfirewall_firewall" "hub" {
  name                = "${var.project_name}-hub-firewall"
  firewall_policy_arn = aws_networkfirewall_firewall_policy.hub.arn
  vpc_id              = aws_vpc.hub.id
  
  dynamic "subnet_mapping" {
    for_each = aws_subnet.hub_public[*].id
    content {
      subnet_id = subnet_mapping.value
    }
  }
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-hub-firewall"
  })
}

resource "aws_networkfirewall_firewall_policy" "hub" {
  name = "${var.project_name}-hub-firewall-policy"
  
  firewall_policy {
    stateless_default_actions          = ["aws:forward_to_sfe"]
    stateless_fragment_default_actions = ["aws:forward_to_sfe"]
    
    stateful_rule_group_reference {
      resource_arn = aws_networkfirewall_rule_group.hub.arn
    }
  }
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-hub-firewall-policy"
  })
}

resource "aws_networkfirewall_rule_group" "hub" {
  capacity = 100
  name     = "${var.project_name}-hub-rule-group"
  type     = "STATEFUL"
  
  rule_group {
    rules_source {
      rules_source_list {
        generated_rules_type = "DENYLIST"
        target_types         = ["TLS_SNI", "HTTP_HOST"]
        targets              = ["malicious-domain.com"]
      }
    }
    
    rule_variables {
      ip_sets {
        key = "HOME_NET"
        ip_set {
          definition = [var.vpc_cidr, var.production_vpc_cidr]
        }
      }
    }
  }
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-hub-rule-group"
  })
}

# VPC Flow Logs
resource "aws_flow_log" "hub" {
  iam_role_arn    = aws_iam_role.flow_logs.arn
  log_destination = aws_cloudwatch_log_group.flow_logs.arn
  traffic_type    = "ALL"
  vpc_id          = aws_vpc.hub.id
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-hub-flow-logs"
  })
}

resource "aws_flow_log" "production" {
  iam_role_arn    = aws_iam_role.flow_logs.arn
  log_destination = aws_cloudwatch_log_group.flow_logs.arn
  traffic_type    = "ALL"
  vpc_id          = aws_vpc.production.id
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-production-flow-logs"
  })
}

resource "aws_cloudwatch_log_group" "flow_logs" {
  name              = "/aws/vpc/${var.project_name}-flow-logs"
  retention_in_days = 30
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-flow-logs"
  })
}

resource "aws_iam_role" "flow_logs" {
  name = "${var.project_name}-flow-logs-role"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }
      }
    ]
  })
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-flow-logs-role"
  })
}

resource "aws_iam_role_policy" "flow_logs" {
  name = "${var.project_name}-flow-logs-policy"
  role = aws_iam_role.flow_logs.id
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Route 53 Private Hosted Zone
resource "aws_route53_zone" "private" {
  name = "internal.${var.project_name}.local"
  
  vpc {
    vpc_id = aws_vpc.hub.id
  }
  
  vpc {
    vpc_id = aws_vpc.production.id
  }
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-private-zone"
  })
}

# Secrets Manager
resource "aws_secretsmanager_secret" "database" {
  name                    = "${var.project_name}/database/credentials"
  description             = "Database credentials"
  recovery_window_in_days = 30
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-db-secret"
  })
}

resource "aws_secretsmanager_secret" "api_keys" {
  name                    = "${var.project_name}/api/keys"
  description             = "API keys"
  recovery_window_in_days = 30
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-api-secret"
  })
}

# KMS Keys
resource "aws_kms_key" "main" {
  description             = "Main KMS key for ${var.project_name}"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-main-key"
  })
}

resource "aws_kms_alias" "main" {
  name          = "alias/${var.project_name}-main"
  target_key_id = aws_kms_key.main.key_id
}

resource "aws_kms_key" "secrets" {
  description             = "KMS key for secrets"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-secrets-key"
  })
}

resource "aws_kms_alias" "secrets" {
  name          = "alias/${var.project_name}-secrets"
  target_key_id = aws_kms_key.secrets.key_id
}