module "efs" {
  source  = "terraform-aws-modules/efs/aws"
  version = "~> 2.0"

  name           = "${local.name}-efs"
  creation_token = "${local.name}-efs"
  encrypted      = true
  kms_key_arn    = module.kms_efs.key_arn

  lifecycle_policy = {
    transition_to_ia = "AFTER_30_DAYS"
  }

  mount_targets = {
    for idx, az in module.vpc.azs :
    az => {
      subnet_id = module.vpc.private_subnets[idx]
    }
  }

  security_group_description = "EFS NFS - acceso restringido (HIPAA)"
  security_group_vpc_id      = module.vpc.vpc_id

  security_group_ingress_rules = {
    nfs_from_vpc = {
      description = "NFS (2049/TCP) desde la VPC"
      cidr_ipv4   = module.vpc.vpc_cidr_block
    }
  }

  access_points = {
    app = {
      name = "${local.name}-ap-app"
      posix_user = {
        uid = 1000
        gid = 1000
      }
      root_directory = {
        path = "/app"
        creation_info = {
          owner_uid   = 1000
          owner_gid   = 1000
          permissions = "750"
        }
      }
    }
  }

  enable_backup_policy = true

  create_replication_configuration = false

  tags = merge(local.common_tags, {
    Component = "EFS"
    DataClass = "PHI"
  })
}