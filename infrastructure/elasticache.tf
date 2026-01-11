module "elasticache" {
  source = "terraform-aws-modules/elasticache/aws"

  cluster_id               = "${local.name}-memcached"
  create_cluster           = true
  create_replication_group = false

  engine         = "memcached"
  engine_version = "1.6.17"
  node_type      = "cache.t4g.small"

  # Un nodo por subnet privada
  num_cache_nodes = length(module.vpc.private_subnets)
  az_mode         = "cross-az"

  maintenance_window = "sun:05:00-sun:09:00"
  apply_immediately  = true

  # Security Group
  vpc_id = module.vpc.vpc_id
  security_group_rules = {
    ingress_vpc = {
      description = "Allow VPC internal traffic"
      cidr_ipv4   = module.vpc.vpc_cidr_block
    }
  }

  # Subnet Group (AWS distribuirá los nodos entre estas subnets)
  subnet_ids = module.vpc.private_subnets

  # Parameter Group
  create_parameter_group = true
  parameter_group_family = "memcached1.6"
  parameters = [
    {
      name  = "idle_timeout"
      value = 60
    }
  ]

  tags = merge(local.common_tags, {
    Component   = "Memcached"
    Environment = "dev"
  })
}
