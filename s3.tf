module "cloudtrail_s3_bucket" {
  source  = "cloudposse/cloudtrail-s3-bucket/aws"
  version = "0.28.0"

  namespace  = "tfg"
  stage      = "prod"
  name       = "cloudtrail-logs"
  attributes = [local.name]

  tags = local.common_tags

  # Public access hardening
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  # Enforce TLS
  allow_ssl_requests_only = true

  # Versioning (recommended for audit/integrity)
  versioning_enabled = true

  # Default encryption (SSE-KMS with your CMK)
  sse_algorithm       = "aws:kms"
  kms_master_key_arn  = module.kms_cloudtrail.key_arn

  # Lifecycle / housekeeping (tune to your retention policy)
  lifecycle_rule_enabled                = true
  abort_incomplete_multipart_upload_days = 7
  standard_transition_days              = 30
  noncurrent_version_transition_days    = 30
  noncurrent_version_expiration_days    = 365
  expiration_days                       = 365

  # Safety
  force_destroy = false
}