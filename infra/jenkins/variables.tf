variable "aws_region" {
  description = "AWS region for the Jenkins infrastructure."
  type        = string
  default     = "ap-south-1"
}

variable "jenkins_domain" {
  description = "Fully qualified domain name for Jenkins."
  type        = string
}

variable "hosted_zone_id" {
  description = "ID of the existing public Route 53 hosted zone."
  type        = string
}

variable "allowed_cidr_blocks" {
  description = "IPv4 CIDR blocks allowed to access Jenkins over HTTPS."
  type        = list(string)

  validation {
    condition     = length(var.allowed_cidr_blocks) > 0 && alltrue([for cidr in var.allowed_cidr_blocks : can(cidrnetmask(cidr))])
    error_message = "Provide at least one valid IPv4 CIDR block."
  }
}

variable "instance_type" {
  description = "EC2 instance type for Jenkins."
  type        = string
  default     = "t3.medium"
}