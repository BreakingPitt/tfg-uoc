module "ecr" {
  source  = "terraform-aws-modules/ecr/aws"
  version = "3.1.0"

  repository_name                 = "${local.name}-app"
  repository_image_tag_mutability = "IMMUTABLE"
  repository_image_scan_on_push   = true

  repository_encryption_type = "KMS"
  repository_kms_key         = module.kms_ecr.key_arn

  repository_force_delete = false

  create_lifecycle_policy           = true
  repository_lifecycle_policy       = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Mantener últimas 30 imágenes etiquetadas"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["v", "release", "prod", "dev"]
          countType     = "imageCountMoreThan"
          countNumber   = 30
        }
        action = { type = "expire" }
      },
      {
        rulePriority = 2
        description  = "Eliminar imágenes sin etiqueta con más de 14 días"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 14
        }
        action = { type = "expire" }
      }
    ]
  })

  repository_read_write_access_arns = [
    "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/github-actions-role"
  ]
  repository_read_access_arns = [
    "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/eks-node-role"
  ]

  tags = merge(local.common_tags, {
    Component       = "ECR"
    Security        = "SupplyChain"
    DataClass       = "Non-PHI"
    ComplianceScope = "HIPAA-Eligible"
  })
}

