variable "aws_region" {
  description = "AWS region for the application infrastructure."
  type        = string
  default     = "eu-west-1"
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