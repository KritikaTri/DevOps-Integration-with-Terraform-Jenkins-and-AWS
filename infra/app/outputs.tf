output "app_url" {
  description = "HTTPS URL for the application."
  value       = "https://${var.app_domain}"
}

output "instance_id" {
  description = "EC2 instance ID for AWS Systems Manager access."
  value       = aws_instance.app.id
}

output "database_host" {
  description = "Private MySQL hostname for the application."
  value       = aws_db_instance.app.address
}

output "database_master_secret_arn" {
  description = "ARN of the RDS-managed master credentials secret."
  value       = aws_db_instance.app.master_user_secret[0].secret_arn
  sensitive   = true
}