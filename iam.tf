module "iam_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"

  name = "example-s3-role"

  trust_policy_permissions = {
    TrustRootUserToAssume = {
      actions = [
        "sts:AssumeRole",
        "sts:TagSession",
      ]
      principals = [{
        type = "AWS"
        identifiers = [
          "arn:aws:iam::835367859851:root",
        ]
      }]
    }
  }

  policies = {
    AmazonS3ReadOnlyAccess  = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
    AmazonS3FullAccess      = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
  }

  tags = {
    Terraform   = "true"
    Environment = "dev"
  }
}
