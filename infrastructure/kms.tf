module "kms_cloudtrail" {
  source  = "terraform-aws-modules/kms/aws"
  version = "~> 2.0"

  description             = "KMS key for CloudTrail logs encryption (HIPAA platform)"
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  multi_region            = false

  aliases = ["alias/${local.name}-cloudtrail"]

  key_administrators = [local.account_root_arn]
  key_owners         = [local.account_root_arn]

  key_statements = [
    {
      sid = "AllowCloudTrailUse"
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
      ]
      principals = [
        {
          type        = "Service"
          identifiers = ["cloudtrail.amazonaws.com"]
        }
      ]
      resources = ["*"]
      conditions = [
        {
          test     = "StringEquals"
          variable = "kms:CallerAccount"
          values   = [data.aws_caller_identity.current.account_id]
        },
        {
          test     = "StringLike"
          variable = "kms:EncryptionContext:aws:cloudtrail:arn"
          values   = ["arn:aws:cloudtrail:*:${data.aws_caller_identity.current.account_id}:trail/*"]
        }
      ]
    }
  ]

  tags = merge(local.common_tags, { Component = "KMS", Purpose = "CloudTrail" })
}

module "kms_cloudwatch" {
  source  = "terraform-aws-modules/kms/aws"
  version = "~> 2.0"

  description             = "KMS key for CloudWatch Logs encryption (HIPAA platform)"
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  multi_region            = false

  aliases = ["alias/${local.name}-cloudwatch-logs"]

  key_administrators = [local.account_root_arn]
  key_owners         = [local.account_root_arn]

  key_statements = [
    {
      sid = "AllowCloudWatchLogsUse"
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
      ]
      principals = [
        {
          type        = "Service"
          identifiers = ["logs.${local.region_name}.amazonaws.com"]
        }
      ]
      resources = ["*"]
      conditions = [
        {
          test     = "StringEquals"
          variable = "kms:CallerAccount"
          values   = [data.aws_caller_identity.current.account_id]
        },
        {
          test     = "StringEquals"
          variable = "kms:ViaService"
          values   = ["logs.${local.region_name}.amazonaws.com"]
        }
      ]
    }
  ]

  tags = merge(local.common_tags, { Component = "KMS", Purpose = "CloudWatchLogs" })
}

module "kms_ecr" {
  source  = "terraform-aws-modules/kms/aws"
  version = "~> 2.0"

  description             = "KMS key for ECR encryption (HIPAA platform)"
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  multi_region            = false

  aliases = ["alias/${local.name}-ecr"]

  key_administrators = [local.account_root_arn]
  key_owners         = [local.account_root_arn]

  key_statements = [
    {
      sid = "AllowECRUse"
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
      ]
      principals = [
        {
          type        = "Service"
          identifiers = ["ecr.${local.region_name}.amazonaws.com"]
        }
      ]
      resources = ["*"]
      conditions = [
        {
          test     = "StringEquals"
          variable = "kms:CallerAccount"
          values   = [data.aws_caller_identity.current.account_id]
        },
        {
          test     = "StringEquals"
          variable = "kms:ViaService"
          values   = ["ecr.${local.region_name}.amazonaws.com"]
        }
      ]
    }
  ]

  tags = merge(local.common_tags, { Component = "KMS", Purpose = "ECR" })
}

module "kms_efs" {
  source  = "terraform-aws-modules/kms/aws"
  version = "~> 2.0"

  description             = "KMS key for EFS encryption (HIPAA platform)"
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  multi_region            = false

  aliases = ["alias/${local.name}-efs"]

  key_administrators = [local.account_root_arn]
  key_owners         = [local.account_root_arn]

  key_statements = [
    {
      sid = "AllowEFSUse"
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
      ]
      principals = [
        {
          type        = "Service"
          identifiers = ["elasticfilesystem.amazonaws.com"]
        }
      ]
      resources = ["*"]
      conditions = [
        {
          test     = "StringEquals"
          variable = "kms:CallerAccount"
          values   = [data.aws_caller_identity.current.account_id]
        }
      ]
    }
  ]

  tags = merge(local.common_tags, { Component = "KMS", Purpose = "EFS" })
}

module "kms_eks" {
  source  = "terraform-aws-modules/kms/aws"
  version = "~> 2.0"

  description             = "KMS key for EKS secrets encryption (HIPAA platform)"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  key_usage               = "ENCRYPT_DECRYPT"

  multi_region = false
  aliases      = ["alias/${local.name}-eks"]

  key_administrators = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
  key_owners         = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]

  key_statements = [
    {
      sid = "AllowEKSToUseKey"
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
      ]
      principals = [
        {
          type        = "Service"
          identifiers = ["eks.amazonaws.com"]
        }
      ]
      resources = ["*"]
    }
  ]

  tags = merge(local.common_tags, { Component = "KMS", Purpose = "EKS" })
}

module "kms_rds" {
  source  = "terraform-aws-modules/kms/aws"
  version = "~> 2.0"

  description             = "KMS key for RDS encryption (HIPAA platform)"
  key_usage               = "ENCRYPT_DECRYPT"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  multi_region            = false

  aliases = ["alias/${local.name}-rds"]

  key_administrators = [local.account_root_arn]
  key_owners         = [local.account_root_arn]

  key_statements = [
    {
      sid = "AllowRDSUse"
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
      ]
      principals = [
        {
          type        = "Service"
          identifiers = ["rds.amazonaws.com"]
        }
      ]
      resources = ["*"]
      conditions = [
        {
          test     = "StringEquals"
          variable = "kms:CallerAccount"
          values   = [data.aws_caller_identity.current.account_id]
        }
      ]
    },
    {
      sid = "AllowSecretsManagerUse"
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
      ]
      principals = [
        {
          type        = "Service"
          identifiers = ["secretsmanager.amazonaws.com"]
        }
      ]
      resources = ["*"]
      conditions = [
        {
          test     = "StringEquals"
          variable = "kms:CallerAccount"
          values   = [data.aws_caller_identity.current.account_id]
        }
      ]
    }
  ]

  tags = merge(local.common_tags, { Component = "KMS", Purpose = "RDS" })
}

module "kms_opensearch" {
  source  = "terraform-aws-modules/kms/aws"
  version = "~> 2.0"

  description             = "KMS key for OpenSearch (HIPAA platform)"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  key_usage               = "ENCRYPT_DECRYPT"
  aliases                 = ["alias/${local.name}-secrets"]

  key_administrators = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
  key_owners         = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]

  key_statements = [
    {
      sid = "AllowSecretsManagerUse"
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
      ]
      principals = [{
        type        = "Service"
        identifiers = ["opensearch.amazonaws.com"]
      }]
      resources = ["*"]
    }
  ]

  tags = merge(local.common_tags, { Component = "KMS", Purpose = "OpenSearch" })
}


module "kms_secrets" {
  source  = "terraform-aws-modules/kms/aws"
  version = "~> 2.0"

  description             = "KMS key for Secrets Manager (HIPAA platform)"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  key_usage               = "ENCRYPT_DECRYPT"
  aliases                 = ["alias/${local.name}-secrets"]

  key_administrators = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
  key_owners         = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]

  key_statements = [
    {
      sid = "AllowSecretsManagerUse"
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
      ]
      principals = [{
        type        = "Service"
        identifiers = ["secretsmanager.amazonaws.com"]
      }]
      resources = ["*"]
    }
  ]

  tags = merge(local.common_tags, { Component = "KMS", Purpose = "SecretManager" })
}

