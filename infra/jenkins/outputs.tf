output "jenkins_url" {
  description = "HTTPS URL for the Jenkins server."
  value       = "https://${var.jenkins_domain}"
}

output "instance_id" {
  description = "EC2 instance ID for AWS Systems Manager access."
  value       = aws_instance.jenkins.id
}