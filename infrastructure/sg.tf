module "sg_rds" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  name        = "${local.name}-rds-sg"
  description = "HIPAA PostgreSQL Security Group"
  vpc_id      = module.vpc.vpc_id

  ingress_with_source_security_group_id = [
    {
      rule                     = "postgresql-tcp"
      source_security_group_id = module.eks.node_security_group_id
      description              = "Access Allowed from EKS nodes only"
    }
  ]

  egress_rules = ["all-all"]

  tags = local.common_tags
}

module "sg_eks" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  name        = "${local.name}-eks-sg"
  description = "HIPAA EKS Security Group"
  vpc_id      = module.vpc.vpc_id

  ingress_rules = []

  egress_rules = ["all-all"]

  tags = merge(local.common_tags, {
    Component = "EKS"
    Purpose   = "AllowedSourceToRDS"
  })
}
