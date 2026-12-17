# Jenkins infrastructure

Terraform provisions a Jenkins server on EC2, an HTTPS load balancer, DNS validation for an ACM certificate, and a Route 53 alias. The instance is managed through AWS Systems Manager; no SSH port is opened.

Mumbai is the default region (`ap-south-1`). Replace the values in `terraform.tfvars.example` with real values in an untracked `terraform.tfvars` file when deployment is approved.

## Requirements

- Terraform 1.5 or later and AWS credentials with permission to manage the resources.
- An existing public Route 53 hosted zone, with its domain delegated to Route 53.
- A Jenkins domain inside that hosted zone and the IPv4 CIDR blocks permitted to access it.

Run `terraform init` and `terraform validate` in this directory to check the configuration. Supply `jenkins_domain`, `hosted_zone_id`, and `allowed_cidr_blocks` through environment variables or a local, untracked Terraform variables file before planning.

The instance profile provides Systems Manager access only. Jenkins needs separately configured, least-privilege AWS credentials before it can manage application infrastructure.

The default Terraform state is local and can contain sensitive data. Use a protected, encrypted remote backend with locking before collaborating or deploying. EC2, the load balancer, and other AWS resources incur charges. Review a plan before creating resources.