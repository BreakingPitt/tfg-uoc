terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.12.0, < 7.0.0"
    }

    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }

    tls = {
      source  = "hashicorp/tls"
      version = ">= 3.0.0, < 5.0.0"
    }

    time = {
      source  = "hashicorp/time"
      version = ">= 0.9.0, < 2.0.0"
    }
  }
}

