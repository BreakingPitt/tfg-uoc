module "rds" {
  source  = "terraform-aws-modules/rds/aws"
  version = "~> 6.0"

  identifier = "${local.name}-postgres"

  engine               = "postgres"
  engine_version       = "15.5"
  family               = "postgres15"
  major_engine_version = "15"

  instance_class        = var.db_instance_class
  allocated_storage     = 50
  max_allocated_storage = 200
  storage_type          = "gp3"

  publicly_accessible = false
  multi_az            = true

  create_db_subnet_group = true
  subnet_ids             = module.vpc.database_subnets

  vpc_security_group_ids = [module.sg_rds.security_group_id]

  db_name  = var.db_name
  username = var.db_username

  manage_master_user_password   = true
  master_user_secret_kms_key_id = module.kms_rds.key_arn

  storage_encrypted = true
  kms_key_id        = module.kms_rds.key_arn

  iam_database_authentication_enabled = true

  create_cloudwatch_log_group            = true
  cloudwatch_log_group_class             = "STANDARD"
  cloudwatch_log_group_kms_key_id        = module.kms_cloudwatch.key_arn
  cloudwatch_log_group_retention_in_days = var.log_retention_days
  cloudwatch_log_group_skip_destroy      = true
  cloudwatch_log_group_tags              = merge(local.common_tags, { Tier = "Observability", DataClass = "Audit" })

  performance_insights_enabled          = true
  performance_insights_kms_key_id       = module.kms_rds.key_arn
  performance_insights_retention_period = 7

  create_db_parameter_group        = true
  enabled_cloudwatch_logs_exports  = ["postgresql", "upgrade"]
  parameters = [
    { name = "rds.force_ssl", value = "1" }
  ]

  backup_retention_period = 35
  backup_window           = "03:00-05:00"
  maintenance_window      = "sun:05:00-sun:06:00"
  copy_tags_to_snapshot   = true

  deletion_protection              = true
  skip_final_snapshot              = false
  final_snapshot_identifier_prefix = "${local.rds_name}-postgres-final"

  apply_immediately = false

  tags = local.rds_common_tags
}
