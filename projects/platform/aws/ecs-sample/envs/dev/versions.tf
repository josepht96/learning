terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Configure a remote backend (S3 + DynamoDB, Terraform Cloud, etc.) before
  # running this in anything beyond a local sandbox. Left as local state here
  # intentionally -- backend setup is out of scope for this module set.
  # backend "s3" {}
}

provider "aws" {
  region = var.aws_region
}
