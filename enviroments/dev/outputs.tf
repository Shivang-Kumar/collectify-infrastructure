output "vpc_id" {
  description = "ID of the Collectify VPC"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.networking.private_subnet_ids
}

output "eks_nodes_security_group_id" {
  description = "ID of the EKS nodes security group"
  value       = module.networking.eks_nodes_security_group_id
}

output "mysql_security_group_id" {
  description = "ID of the MySQL security group"
  value       = module.networking.mysql_security_group_id
}   


output "ecr_repository_name" {
  value = module.ecr.repository_name
}

output "ecr_repository_arn" {
  value = module.ecr.repository_arn
}

output "ecr_repository_url" {
  value = module.ecr.repository_url
}