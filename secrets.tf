module "opensearch_master_secret" {
  source  = "terraform-aws-modules/secrets-manager/aws"
  version = "~> 1.3"

  name_prefix             = "${local.name}-opensearch-master-"
  description             = "OpenSearch master credentials (${local.name})"
  recovery_window_in_days = 30

  kms_key_id = module.kms_secrets.key_arn #

  create_policy       = true
  block_public_policy = true

  policy_statements = {
    root_describe = {
      sid = "AllowAccountDescribe"
      principals = [{
        type        = "AWS"
        identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
      }]
      actions   = ["secretsmanager:DescribeSecret"]
      resources = ["*"]
    }
  }

  ignore_secret_changes = true

  secret_string = jsonencode({
    service  = "opensearch"
    username = var.opensearch_master_username
    password = random_password.opensearch_master.result
  })

  tags = merge(local.common_tags, {
    Component = "OpenSearch"
    DataClass = "Credentials"
  })
}
