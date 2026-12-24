
output "vpc_id" {
  description = "ID of the Collectify VPC"
  value       = aws_vpc.collectify.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value = [
    aws_subnet.public_1.id,
    aws_subnet.public_2.id
  ]
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value = [
    aws_subnet.private_1.id,
    aws_subnet.private_2.id
  ]
}

output "eks_nodes_security_group_id" {
  description = "ID of the EKS nodes security group"
  value       = aws_security_group.eks_nodes.id
}

output "mysql_security_group_id" {
  description = "ID of the MySQL security group"
  value       = aws_security_group.mysql.id
}
