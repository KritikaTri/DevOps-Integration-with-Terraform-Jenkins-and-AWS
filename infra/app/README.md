# Application infrastructure

Terraform provisions an EC2 application server, a private MySQL database, an HTTPS load balancer, an ACM certificate, and a Route 53 alias. The database accepts connections only from the application server. AWS Systems Manager provides server access without opening SSH.

## Requirements

- Terraform 1.10 or later and AWS credentials with permission to manage the resources.
- An existing public Route 53 hosted zone, with its domain delegated to Route 53.
- An application domain inside that zone, approved IPv4 access CIDRs, and a unique final database snapshot identifier.

Mumbai is the default region (`ap-south-1`). Replace the values in `terraform.tfvars.example` with real values in an untracked `terraform.tfvars` file when deployment is approved.

Run `terraform init -backend=false` and `terraform validate` in this directory to check the configuration without connecting to AWS. Before planning or applying, create a protected S3 state bucket and run `terraform init -reconfigure -backend-config=PATH` with a local backend configuration file specifying `bucket`, `key`, and `region`. Enable bucket versioning and restrict access; state is encrypted and uses an S3 lock file. Supply `app_domain`, `hosted_zone_id`, `allowed_cidr_blocks`, `final_snapshot_identifier`, `app_repository`, `app_revision`, and `database_secret_arn` through environment variables or a local, untracked Terraform variables file before planning. The repository must be public and the revision must be the full commit SHA containing the deployment launcher.

Run `terraform test` for offline mocked infrastructure tests.

RDS manages the master password in Secrets Manager. Provision a separate application database user and store its `username` and `password` as JSON in a Secrets Manager secret in the same AWS region. Use the ARN of that application secret for `database_secret_arn`, not the RDS master secret. The user needs `SELECT`, `INSERT`, and `CREATE` privileges on the `records` database. The instance can read only the configured secret; use the AWS managed Secrets Manager KMS key. No database password belongs in Terraform variables, user data, or Git.

The EC2 startup script installs the app at the specified revision and starts it using Gunicorn on port 8000. The service retries startup until the application database user and secret are configured. Credentials are loaded at service startup; restart the service after rotating the application secret. Updating the revision replaces the EC2 instance; automate non-disruptive deployments separately. The application has no authentication; restrict access appropriately.

## Jenkins pipeline

Configure a Pipeline job using the repository's root `Jenkinsfile`, with the Credentials Binding plugin installed. The default `validate` action runs application tests and offline Terraform checks without AWS access. The `plan` and `apply` actions also require:

- A Jenkins secret-file credential named `terraform-backend-config`, containing the S3 backend `bucket`, `key`, and `region` settings.
- AWS credentials with least-privilege access to the infrastructure and the state bucket, including read, write, and delete permissions for the S3 lock file.
- The required Terraform inputs supplied as Jenkins environment variables using the `TF_VAR_` prefix, except `app_revision`, which the pipeline sets to the checked-out commit SHA. The app repository URL must identify this same public repository.

The `apply` action pauses for approval after the plan. Restrict Jenkins job and approval permissions to trusted users. The saved plan is deleted after the build and is not archived; review the plan in the build output before approving.

Database deletion protection is enabled. Disabling it and taking a final snapshot require deliberate configuration changes. Terraform state and plan files can contain sensitive data. EC2, RDS, the load balancer, and other AWS resources incur charges. Review a plan before creating resources.