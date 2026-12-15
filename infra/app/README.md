# Application infrastructure

Terraform provisions an EC2 application server, a private MySQL database, an HTTPS load balancer, an ACM certificate, and a Route 53 alias. The database accepts connections only from the application server. AWS Systems Manager provides server access without opening SSH.

## Requirements

- Terraform 1.5 or later and AWS credentials with permission to manage the resources.
- An existing public Route 53 hosted zone, with its domain delegated to Route 53.
- An application domain inside that zone, approved IPv4 access CIDRs, and a unique final database snapshot identifier.

Run `terraform init` and `terraform validate` in this directory to check the configuration. Supply `app_domain`, `hosted_zone_id`, `allowed_cidr_blocks`, and `final_snapshot_identifier` through environment variables or a local, untracked Terraform variables file before planning.

Run `terraform test` with Terraform 1.7 or later for offline mocked infrastructure tests.

RDS manages the master password in Secrets Manager. Provision a separate least-privilege application database user and securely configure the app's database environment variables during deployment. The instance profile currently grants Systems Manager access only.

This configuration installs server prerequisites but does not deploy or start the application. The load balancer target remains unhealthy until an application server listens on port 8000 and responds to `/health`. The application has no authentication; restrict access appropriately.

Database deletion protection is enabled. Disabling it and taking a final snapshot require deliberate configuration changes. The default Terraform state is local and can contain sensitive data; use an encrypted remote backend with locking before collaborating or deploying. EC2, RDS, the load balancer, and other AWS resources incur charges. Review a plan before creating resources.