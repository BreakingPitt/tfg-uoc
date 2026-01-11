module "opensearch" {
  source  = "terraform-aws-modules/opensearch/aws"
  version = "~> 2.4"

  domain_name    = "${local.name}-opensearch"
  engine_version = var.opensearch_engine_version

  vpc_options = {
    subnet_ids = module.vpc.private_subnets
  }

  security_group_rules = {
    ingress_https_from_vpc = {
      type        = "ingress"
      from_port   = 443
      to_port     = 443
      ip_protocol = "tcp"
      cidr_ipv4   = module.vpc.vpc_cidr_block
      description = "HTTPS from within the VPC"
    }
  }

  cluster_config = {
    instance_type          = var.opensearch_instance_type
    instance_count         = var.opensearch_instance_count
    zone_awareness_enabled = true
    zone_awareness_config  = { availability_zone_count = var.opensearch_az_count }

    dedicated_master_enabled = var.opensearch_dedicated_master_enabled
    dedicated_master_type    = var.opensearch_master_instance_type
    dedicated_master_count   = var.opensearch_master_instance_count
  }

  ebs_options = {
    ebs_enabled = true
    volume_type = "gp3"
    volume_size = var.opensearch_ebs_volume_size
  }

  domain_endpoint_options = {
    enforce_https       = true
    tls_security_policy = "Policy-Min-TLS-1-2-2019-07"
  }

  encrypt_at_rest = {
    enabled    = true
    kms_key_id = module.kms_opensearch.key_arn
  }

  node_to_node_encryption = {
    enabled = true
  }

  advanced_security_options = {
    enabled                        = true
    internal_user_database_enabled = true
    anonymous_auth_enabled         = false

    master_user_options = {
      master_user_name     = local.opensearch_master_secret.username
      master_user_password = local.opensearch_master_secret.password
    }
  }

  log_publishing_options = [
    { log_type = "ES_APPLICATION_LOGS" },
    { log_type = "AUDIT_LOGS" },
    { log_type = "INDEX_SLOW_LOGS" },
    { log_type = "SEARCH_SLOW_LOGS" }
  ]

  cloudwatch_log_group_kms_key_id        = module.kms_cloudwatch.key_arn
  cloudwatch_log_group_retention_in_days = var.log_retention_days

  access_policy_statements = {
    AllowFromVpcOnly = {
      effect = "Allow"
      actions = [
        "es:ESHttp*"
      ]
      principals = [
        {
          type        = "*"
          identifiers = ["*"]
        }
      ]
      conditions = [
        {
          test     = "StringEquals"
          variable = "aws:SourceVpc"
          values   = [module.vpc.vpc_id]
        }
      ]
    }
  }

  tags = merge(local.common_tags, {
    Service   = "OpenSearch"
    Tier      = "Data"
    DataClass = "PHI"
  })
}
