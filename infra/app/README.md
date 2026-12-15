# Application infrastructure

Terraform provisions an EC2 application server, a private MySQL database, an HTTPS load balancer, an ACM certificate, and a Route 53 alias. The database accepts connections only from the application server. AWS Systems Manager provides server access without opening SSH.

## Requirements

- Terraform 1.5 or later and AWS credentials with permission to manage the resources.
- An existing public Route 53 hosted zone, with its domain delegated to Route 53.
- An application domain inside that zone, approved IPv4 access CIDRs, and a unique final database snapshot identifier.

Run `terraform init` and `terraform validate` in this directory to check the configuration. Supply `app_domain`, `hosted_zone_id`, `allowed_cidr_blocks`, `final_snapshot_identifier`, `app_repository`, `app_revision`, and `database_secret_arn` through environment variables or a local, untracked Terraform variables file before planning. The repository must be public and the revision must be the full commit SHA containing the deployment launcher.

Run `terraform test` with Terraform 1.7 or later for offline mocked infrastructure tests.

RDS manages the master password in Secrets Manager. Provision a separate application database user and store its `username` and `password` as JSON in a Secrets Manager secret in the same AWS region. Use the ARN of that application secret for `database_secret_arn`, not the RDS master secret. The user needs `SELECT`, `INSERT`, and `CREATE` privileges on the `records` database. The instance can read only the configured secret; use the AWS managed Secrets Manager KMS key. No database password belongs in Terraform variables, user data, or Git.

The EC2 startup script installs the app at the specified revision and starts it using Gunicorn on port 8000. The service retries startup until the application database user and secret are configured. Credentials are loaded at service startup; restart the service after rotating the application secret. Updating the revision replaces the EC2 instance; automate non-disruptive deployments separately. The application has no authentication; restrict access appropriately.

Database deletion protection is enabled. Disabling it and taking a final snapshot require deliberate configuration changes. The default Terraform state is local and can contain sensitive data; use an encrypted remote backend with locking before collaborating or deploying. EC2, RDS, the load balancer, and other AWS resources incur charges. Review a plan before creating resources.