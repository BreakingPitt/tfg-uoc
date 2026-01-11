module "route53_public" {
  source = "terraform-aws-modules/route53/aws"

  name    = var.domain_name
  comment = "Public hosted zone for ${var.domain_name}"

  records = {
    "app" = {
      name = "app"
      type = "A"
      alias = {
        name    = module.public_alb.dns_name
        zone_id = module.public_alb.zone_id
      }
    }
  }

  tags = merge(local.common_tags, {
    Scope     = "Public"
    DataClass = "NonPHI"
  })
}


module "route53_private" {
  source = "terraform-aws-modules/route53/aws"

  name         = "corp.${var.domain_name}"
  comment      = "Private hosted zone for internal services"
  private_zone = true

  vpc = {
    main = {
      vpc_id     = module.vpc.vpc_id
      vpc_region = data.aws_region.current.id
    }
  }

  records = {
    # RDS
    "db" = {
      name    = "db"
      type    = "CNAME"
      ttl     = 60
      records = [module.rds.db_instance_domain_fqdn]
    }

    # EFS
    "efs" = {
      name    = "efs"
      type    = "CNAME"
      ttl     = 60
      records = [module.efs.dns_name]
    }

    # Ingress interno de EKS
    "ingress" = {
      name = "ingress"
      type = "A"
      alias = {
        name    = module.internal_alb.dns_name
        zone_id = module.internal_alb.zone_id
      }

    }
  }

  tags = merge(local.common_tags, {
    Scope     = "Private"
    DataClass = "PHI"
  })
}

module "route53_cluster" {
  source = "terraform-aws-modules/route53/aws"

  name         = "cluster.${var.domain_name}"
  comment      = "Private hosted zone for EKS service discovery"
  private_zone = true

  vpc = {
    main = {
      vpc_id     = module.vpc.vpc_id
      vpc_region = data.aws_region.current.id
    }
  }

  records = {
    "service1" = {
      name    = "service1"
      type    = "CNAME"
      ttl     = 10
      records = ["service1.namespace.svc.cluster.local"]
    }
  }

  tags = merge(local.common_tags, {
    Scope     = "Private"
    DataClass = "PHI"
  })
}

