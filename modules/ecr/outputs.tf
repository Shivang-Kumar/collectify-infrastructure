output "repository_name" {
  description = "Name of the ECR repository"
  value       = aws_ecr_repository.collectify.name
}

output "repository_arn" {
  description = "ARN of the ECR repository"
  value       = aws_ecr_repository.collectify.arn
}

output "repository_url" {
  description = "URL of the ECR repository"
  value       = aws_ecr_repository.collectify.repository_url
}