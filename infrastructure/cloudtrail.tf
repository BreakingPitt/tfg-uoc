module "cloudtrail" {
  source  = "cloudposse/cloudtrail/aws"
  version = "0.24.0"

  namespace  = "tfg"
  stage      = "prod"
  name       = "cloudtrail"
  attributes = [local.name]

tags = merge(local.common_tags, {
    Component = "CloudTrail"
  })
  enable_logging             = true
  enable_log_file_validation = true

  include_global_service_events = true
  is_multi_region_trail         = true

  s3_bucket_name = module.cloudtrail_s3_bucket.bucket_id
  s3_key_prefix  = "cloudtrail"

  kms_key_arn = module.kms_cloudtrail.key_arn
}