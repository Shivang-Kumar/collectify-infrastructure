terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region  = "eu-north-1"
  profile = "collectify"
}

module "networking" {
  source = "../../modules/networking"

  vpc_cidr = "10.50.0.0/16"

  public_subnet_cidrs = [
    "10.50.1.0/24",
    "10.50.2.0/24"
  ]

  private_subnet_cidrs = [
    "10.50.11.0/24",
    "10.50.12.0/24"
  ]

  availability_zones = [
    "eu-north-1a",
    "eu-north-1b"
  ]

  project     = "collectify"
  environment = "dev"
}


module "ecr" {
  source = "../../modules/ecr"

  project     = "collectify"
  environment = "dev"
}

data "aws_caller_identity" "current" {}

output "aws_account_id" {
  value = data.aws_caller_identity.current.account_id
}