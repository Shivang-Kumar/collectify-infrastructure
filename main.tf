terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
  backend "s3" {
  bucket       = "collectify-terraform-state-173322644047-eu-north-1"
  key          = "collectify/terraform.tfstate"
  region       = "eu-north-1"
  profile      = "collectify"
  encrypt      = true
  use_lockfile = true
}
}

provider "aws" {
  region  = "eu-north-1"
  profile = "collectify"
}



resource "aws_s3_bucket" "terraform_state" {
  bucket = "collectify-terraform-state-173322644047-eu-north-1"

  tags = {
    Name        = "collectify-terraform-state"
    Environment = "learning"
    Purpose     = "Terraform remote state"
  }
}

resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}



resource "aws_vpc" "collectify" {
  cidr_block           = "10.50.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "collectify-vpc"
    Environment = "learning"
    Project     = "collectify"
  }
}



resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.collectify.id
  cidr_block              = "10.50.1.0/24"
  availability_zone       = "eu-north-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "collectify-public-subnet-1"
    Type = "public"
  }
}

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.collectify.id
  cidr_block              = "10.50.2.0/24"
  availability_zone       = "eu-north-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "collectify-public-subnet-2"
    Type = "public"
  }
}


resource "aws_subnet" "private_1" {
  vpc_id            = aws_vpc.collectify.id
  cidr_block        = "10.50.11.0/24"
  availability_zone = "eu-north-1a"

  tags = {
    Name = "collectify-private-subnet-1"
    Type = "private"
  }
}

resource "aws_subnet" "private_2" {
  vpc_id            = aws_vpc.collectify.id
  cidr_block        = "10.50.12.0/24"
  availability_zone = "eu-north-1b"

  tags = {
    Name = "collectify-private-subnet-2"
    Type = "private"
  }
}



data "aws_caller_identity" "current" {}

output "aws_account_id" {
  value = data.aws_caller_identity.current.account_id
}


resource "aws_internet_gateway" "collectify" {
  vpc_id = aws_vpc.collectify.id

  tags = {
    Name        = "collectify-igw"
    Environment = "learning"
    Project     = "collectify"
  }
}
