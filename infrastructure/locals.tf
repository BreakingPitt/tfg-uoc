locals {
  name = "hipaa-prod"

  common_tags = {
    CreatedBy   = "CI/CD Pipeline"
    Environment = "Production"
    ManagedBy   = "OpenTofu"
    Project     = "HIPAA Compliant Infra"
    Owner       = "Pedro Garcia Rodriguez"
    Version     = "1.0.0"
    Compliance  = "HIPAA"
  }

  database_subnet_tags = {
    Tier = "Database"
  }

  public_subnet_tags = {
    "kubernetes.io/role/elb" = "1"
    Tier                     = "Public"
  }

  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = "1"
    Tier                              = "Application"
  }

  rds_name = "${local.name}-rds"

  rds_common_tags = {
    Name      = "${local.rds_name}-postgres"
    Tier      = "Database"
    DataClass = "PHI"
  }

  vpce_route_table_ids = distinct(flatten([
    module.vpc.private_route_table_ids,
    try(module.vpc.database_route_table_ids, []),
    try(module.vpc.elasticache_route_table_ids, [])
  ]))

  account_root_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
  region_name = data.aws_region.current.region
  opensearch_master_secret = jsondecode(data.aws_secretsmanager_secret_version.opensearch_master.secret_string)
}

