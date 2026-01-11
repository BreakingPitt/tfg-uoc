module "acm_public" {
  source  = "terraform-aws-modules/acm/aws"
  version = "~> 5.0"

  domain_name               = var.domain_name
  subject_alternative_names = ["*.${var.domain_name}"]

  zone_id = module.route53_public.id

  validation_method = "DNS"

 tags = merge(local.common_tags, {
    Component = "EFS"
    Scope = "Public"
  })
}


module "acm_internal" {
  source  = "terraform-aws-modules/acm/aws"
  version = "~> 5.0"

  domain_name               = "corp.${var.domain_name}"
  subject_alternative_names = ["*.corp.${var.domain_name}"]

  zone_id = module.route53_private.id

  validation_method = "DNS"

  tags = merge(local.common_tags, {
    Component = "EFS"
    Scope     = "Private"
  })
}
