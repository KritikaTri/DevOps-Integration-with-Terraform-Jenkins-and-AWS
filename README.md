# DevOps Integration with Terraform, Jenkins, and AWS

A Flask application backed by MySQL, with Terraform configurations for its AWS infrastructure and a Jenkins pipeline for validation and controlled deployment.

## Architecture

```mermaid
flowchart LR
    User -->|HTTPS| AppALB[Application load balancer]
    AppALB --> AppEC2[Flask on EC2]
    AppEC2 --> RDS[Private MySQL on RDS]
    AppEC2 --> Secret[Application credentials in Secrets Manager]
    Jenkins[Jenkins on EC2] -->|Review and apply| Terraform[Terraform]
    Terraform --> AppALB
    Terraform --> AppEC2
    Terraform --> RDS
    Terraform --> State[Encrypted S3 state with locking]
```

The application has no authentication. Restrict its HTTPS access to trusted networks. Jenkins has its own VPC and HTTPS load balancer; access to both EC2 instances is through AWS Systems Manager rather than SSH.

## Local application

Requirements: Python 3.9 or later and, for record operations, an accessible MySQL database.

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt -r deploy/requirements.txt
.venv/bin/python -m unittest discover -s tests -v
.venv/bin/flask --app app run
```

Set `DB_HOST`, `DB_NAME`, `DB_USER`, and `DB_PASSWORD` in the environment before using the database. Keep passwords out of Git and terminal history. Initialize the table once with `.venv/bin/flask --app app init-db`; the database user needs `CREATE`, `SELECT`, and `INSERT` privileges. Without database settings, the app still starts and `/health` responds, but record operations return an error.

## Infrastructure and pipeline

- `infra/jenkins`: Jenkins EC2, networking, DNS, and HTTPS configuration.
- `infra/app`: application EC2, private RDS, networking, DNS, and HTTPS configuration.
- `deploy`: application startup and Secrets Manager integration.
- `Jenkinsfile`: application tests, Terraform validation, optional plan, and approval-gated apply.

Terraform configurations require an existing public Route 53 hosted zone and AWS credentials. The app stack also requires a protected S3 state bucket and a separate application database secret. The Jenkins stack currently uses local Terraform state; configure a protected remote backend before deploying it. See the infrastructure READMEs for inputs, permissions, and state handling.

The default Jenkins pipeline action only validates. Planning requires configured AWS credentials, Terraform inputs, and a Jenkins backend configuration credential. Applying requires an explicit approval after reviewing the plan. The checked-out commit SHA determines the application version.

AWS resources incur charges. Deployment and database provisioning require deliberate setup and approval; Terraform validation alone does not create resources or verify a live deployment.