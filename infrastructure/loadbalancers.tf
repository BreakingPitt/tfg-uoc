############################################
# Load Balancers (ALB)
############################################

module "public_alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "~> 10.0"

  name = "${local.name}-public-alb"

  vpc_id  = module.vpc.vpc_id
  subnets = module.vpc.public_subnets

  load_balancer_type = "application"
  internal           = false

  # Security Group rules
  security_group_ingress_rules = {
    https = {
      from_port   = 443
      to_port     = 443
      ip_protocol = "tcp"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

  # Importante: permitir que el ALB conecte con targets dentro de la VPC
  security_group_egress_rules = {
    all_to_vpc = {
      ip_protocol = "-1"
      cidr_ipv4   = module.vpc.vpc_cidr_block
    }
  }

  listeners = {
    https = {
      port            = 443
      protocol        = "HTTPS"
      certificate_arn = module.acm_public.acm_certificate_arn

      forward = {
        target_group_key = "public_tg"
      }
    }
  }

  target_groups = {
    public_tg = {
      name_prefix = "pub"
      protocol    = "HTTP"
      port        = 80
      target_type = "ip"

      # ✅ Evita que el módulo intente crear aws_lb_target_group_attachment (y pedir target_id)
      create_attachment = false

      # (Opcional pero recomendable)
      health_check = {
        enabled  = true
        path     = "/"
        matcher  = "200-399"
        protocol = "HTTP"
      }
    }
  }
}

module "internal_alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "~> 10.0"

  name = "${local.name}-internal-alb"

  vpc_id  = module.vpc.vpc_id
  subnets = module.vpc.private_subnets

  load_balancer_type = "application"
  internal           = true

  # Security Group rules
  security_group_ingress_rules = {
    https_from_vpc = {
      from_port   = 443
      to_port     = 443
      ip_protocol = "tcp"
      cidr_ipv4   = module.vpc.vpc_cidr_block
    }
  }

  # Importante: permitir que el ALB conecte con targets dentro de la VPC
  security_group_egress_rules = {
    all_to_vpc = {
      ip_protocol = "-1"
      cidr_ipv4   = module.vpc.vpc_cidr_block
    }
  }

  listeners = {
    https = {
      port            = 443
      protocol        = "HTTPS"
      certificate_arn = module.acm_internal.acm_certificate_arn

      forward = {
        target_group_key = "internal_tg"
      }
    }
  }

  target_groups = {
    internal_tg = {
      name_prefix = "int"
      protocol    = "HTTP"
      port        = 80
      target_type = "ip"

      # ✅ Evita que el módulo intente crear aws_lb_target_group_attachment (y pedir target_id)
      create_attachment = false

      # (Opcional pero recomendable)
      health_check = {
        enabled  = true
        path     = "/"
        matcher  = "200-399"
        protocol = "HTTP"
      }
    }
  }
}
