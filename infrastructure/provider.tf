provider "aws" {
  region  = "eu-west-1"
  profile = "default"

  default_tags {
    tags = local.common_tags
  }
}
