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

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.collectify.id

  tags = {
    Name        = "collectify-public-rt"
    Environment = "learning"
    Project     = "collectify"
  }
}
resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.collectify.id
}

resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public.id
}
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.collectify.id

  tags = {
    Name        = "collectify-private-rt"
    Environment = "learning"
    Project     = "collectify"
  }
}

resource "aws_route_table_association" "private_1" {
  subnet_id      = aws_subnet.private_1.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "private_2" {
  subnet_id      = aws_subnet.private_2.id
  route_table_id = aws_route_table.private.id
}

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name        = "collectify-nat-eip"
    Environment = "learning"
    Project     = "collectify"
  }
}

resource "aws_nat_gateway" "collectify" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public_1.id

  tags = {
    Name        = "collectify-nat-gateway"
    Environment = "learning"
    Project     = "collectify"
  }

  depends_on = [aws_internet_gateway.collectify]
}

resource "aws_route" "private_nat" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.collectify.id
}

resource "aws_security_group" "eks_nodes" {
  name        = "collectify-eks-nodes-sg"
  description = "Security group for Collectify EKS worker nodes"
  vpc_id      = aws_vpc.collectify.id

   tags = {
    Name        = "collectify-eks_nodes-sg"
    Environment = "learning"
    Project     = "collectify"
  }
}

resource "aws_security_group" "mysql" {
  name        = "collectify-mysql-sg"
  description = "Security group for Collectify MySQL"
  vpc_id      = aws_vpc.collectify.id

  egress = []
  
  tags = {
    Name        = "collectify-mysql-sg"
    Environment = "learning"
    Project     = "collectify"
  }
}

resource "aws_vpc_security_group_ingress_rule" "mysql_from_eks" {
  security_group_id            = aws_security_group.mysql.id
  referenced_security_group_id = aws_security_group.eks_nodes.id

  description = "Allow MySQL access from EKS worker nodes"
  ip_protocol = "tcp"
  from_port   = 3306
  to_port     = 3306
}

resource "aws_vpc_security_group_ingress_rule" "eks_nodes_self" {
  security_group_id            = aws_security_group.eks_nodes.id
  referenced_security_group_id = aws_security_group.eks_nodes.id

  description = "Allow communication between EKS worker nodes"
  ip_protocol = "-1"
}