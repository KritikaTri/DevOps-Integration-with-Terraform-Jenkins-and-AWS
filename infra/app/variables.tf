variable "aws_region" {
  description = "AWS region for the application infrastructure."
  type        = string
  default     = "ap-south-1"
}

variable "app_domain" {
  description = "Fully qualified domain name for the application."
  type        = string
}

variable "hosted_zone_id" {
  description = "ID of the existing public Route 53 hosted zone."
  type        = string
}

variable "allowed_cidr_blocks" {
  description = "IPv4 CIDR blocks allowed to access the application over HTTPS."
  type        = list(string)

  validation {
    condition     = length(var.allowed_cidr_blocks) > 0 && alltrue([for cidr in var.allowed_cidr_blocks : can(cidrnetmask(cidr))])
    error_message = "Provide at least one valid IPv4 CIDR block."
  }
}

variable "instance_type" {
  description = "EC2 instance type for the application server."
  type        = string
  default     = "t3.micro"
}

variable "database_instance_class" {
  description = "RDS instance class for MySQL."
  type        = string
  default     = "db.t3.micro"
}

variable "final_snapshot_identifier" {
  description = "Unique identifier to use for the final database snapshot."
  type        = string
}

variable "app_repository" {
  description = "HTTPS URL of the public GitHub repository containing the app."
  type        = string

  validation {
    condition     = can(regex("^https://github[.]com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+[.]git$", var.app_repository))
    error_message = "Provide a public GitHub HTTPS repository URL ending in .git."
  }
}

variable "app_revision" {
  description = "Full Git commit SHA to deploy."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{40}$", var.app_revision))
    error_message = "Provide a full lowercase 40-character Git commit SHA."
  }
}

variable "database_secret_arn" {
  description = "ARN of a Secrets Manager secret for the application database user."
  type        = string

  validation {
    condition     = can(regex("^arn:[a-z0-9-]+:secretsmanager:[a-z0-9-]+:[0-9]{12}:secret:[A-Za-z0-9/_+=.@-]+$", var.database_secret_arn))
    error_message = "Provide a valid Secrets Manager secret ARN."
  }
}