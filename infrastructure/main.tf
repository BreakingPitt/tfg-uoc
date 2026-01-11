module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.1.2"

  name = "hipaa-prod-vpc"
  cidr = "10.0.0.0/16"

  azs = ["eu-west-1a", "eu-west-1b", "eu-west-1c"]

  database_subnets    = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
  elasticache_subnets = ["10.0.104.0/24", "10.0.105.0/24", "10.0.106.0/24"]
  private_subnets     = ["10.0.16.0/20", "10.0.32.0/20", "10.0.48.0/20"]
  public_subnets      = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]

  create_database_subnet_group          = true
  create_database_subnet_route_table    = true
  create_elasticache_subnet_group       = true
  create_elasticache_subnet_route_table = true

  enable_nat_gateway     = true
  single_nat_gateway     = false
  one_nat_gateway_per_az = true

  enable_dns_hostnames = true
  enable_dns_support   = true

  enable_flow_log                      = true
  create_flow_log_cloudwatch_log_group = true
  create_flow_log_cloudwatch_iam_role  = true
  flow_log_max_aggregation_interval    = 60

  flow_log_cloudwatch_log_group_retention_in_days = 180

  database_subnet_tags = local.database_subnet_tags

  private_subnet_tags = local.private_subnet_tags
  public_subnet_tags  = local.public_subnet_tags

  tags = local.common_tags
}

module "vpc_endpoints" {
  source  = "terraform-aws-modules/vpc/aws//modules/vpc-endpoints"
  version = "5.1.2"

  vpc_id = module.vpc.vpc_id

  # SG para endpoints de tipo Interface (PrivateLink)
  create_security_group      = true
  security_group_name_prefix = "hipaa-vpce-"
  security_group_description = "Security group for Interface VPC Endpoints"
  security_group_rules = {
    ingress_https = {
      description = "HTTPS desde la VPC"
      cidr_blocks = [module.vpc.vpc_cidr_block]
    }
  }

  endpoints = {
    logs = {
      service             = "logs"
      service_type        = "Interface"
      subnet_ids          = module.vpc.private_subnets
      private_dns_enabled = true
      tags                = { Name = "hipaa-vpce-logs" }
    }

    kms = {
      service             = "kms"
      service_type        = "Interface"
      subnet_ids          = module.vpc.private_subnets
      private_dns_enabled = true
      tags                = { Name = "hipaa-vpce-kms" }
    }

    secretsmanager = {
      service             = "secretsmanager"
      service_type        = "Interface"
      subnet_ids          = module.vpc.private_subnets
      private_dns_enabled = true
      tags                = { Name = "hipaa-vpce-secretsmanager" }
    }
    s3 = {
      service         = "s3"
      service_type    = "Gateway"
      route_table_ids = local.vpce_route_table_ids
      tags            = { Name = "hipaa-vpce-s3" }
    }

    sts = {
      service             = "sts"
      service_type        = "Interface"
      subnet_ids          = module.vpc.private_subnets
      private_dns_enabled = true
      tags                = { Name = "hipaa-vpce-sts" }
    }
    ssm = {
      service             = "ssm"
      service_type        = "Interface"
      subnet_ids          = module.vpc.private_subnets
      private_dns_enabled = true
      tags                = { Name = "hipaa-vpce-ssm" }
    }

    ec2messages = {
      service             = "ec2messages"
      service_type        = "Interface"
      subnet_ids          = module.vpc.private_subnets
      private_dns_enabled = true
      tags                = { Name = "hipaa-vpce-ec2messages" }
    }

    ssmmessages = {
      service             = "ssmmessages"
      service_type        = "Interface"
      subnet_ids          = module.vpc.private_subnets
      private_dns_enabled = true
      tags                = { Name = "hipaa-vpce-ssmmessages" }
    }
    
    ecr_api = {
      service             = "ecr.api"
      service_type        = "Interface"
      subnet_ids          = module.vpc.private_subnets
      private_dns_enabled = true
      tags                = { Name = "hipaa-vpce-ecr-api" }
    }

    ecr_dkr = {
      service             = "ecr.dkr"
      service_type        = "Interface"
      subnet_ids          = module.vpc.private_subnets
      private_dns_enabled = true
      tags                = { Name = "hipaa-vpce-ecr-dkr" }
    }
  }

  tags = local.common_tags
}
