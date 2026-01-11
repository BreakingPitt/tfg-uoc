terraform {
  backend "s3" {
    bucket         = "opentofu-hipaa-state-bucket"
    key            = "hipaa-infra-project/opentofu.tfstate"
    region         = "eu-west-1"
    encrypt        = true
    dynamodb_table = "opentofu-hipaa-state-lock"
  }
}

