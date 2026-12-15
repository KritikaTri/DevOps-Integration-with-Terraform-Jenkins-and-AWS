mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["eu-west-1a", "eu-west-1b"]
    }
  }

  mock_data "aws_ami" {
    defaults = {
      id = "ami-0123456789abcdef0"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }

}

variables {
  app_domain                = "app.example.com"
  hosted_zone_id            = "Z123456789"
  allowed_cidr_blocks       = ["192.0.2.0/24"]
  final_snapshot_identifier = "records-test-final"
  app_repository            = "https://github.com/example/records.git"
  app_revision              = "0123456789abcdef0123456789abcdef01234567"
  database_secret_arn       = "arn:aws:secretsmanager:eu-west-1:123456789012:secret:records-app-example"
}

run "private_database_and_restricted_server" {
  command = plan

  assert {
    condition     = !aws_db_instance.app.publicly_accessible && aws_db_instance.app.storage_encrypted && aws_db_instance.app.deletion_protection
    error_message = "The database must be private, encrypted, and protected from deletion."
  }

  assert {
    condition     = aws_db_instance.app.manage_master_user_password
    error_message = "RDS must manage the database master password."
  }

  assert {
    condition     = length(aws_security_group.server.ingress) == 1 && alltrue([for rule in aws_security_group.server.ingress : rule.from_port == 8000 && rule.to_port == 8000 && try(length(rule.cidr_blocks), 0) == 0 && try(length(rule.ipv6_cidr_blocks), 0) == 0])
    error_message = "The application server must only accept traffic on port 8000 from a security group."
  }

  assert {
    condition     = length(aws_security_group.database.ingress) == 1 && alltrue([for rule in aws_security_group.database.ingress : rule.from_port == 3306 && rule.to_port == 3306 && try(length(rule.cidr_blocks), 0) == 0 && try(length(rule.ipv6_cidr_blocks), 0) == 0])
    error_message = "The database must only accept MySQL traffic from a security group."
  }

  assert {
    condition     = aws_instance.app.metadata_options[0].http_tokens == "required"
    error_message = "The application instance must require IMDSv2."
  }

  assert {
    condition     = jsondecode(aws_iam_role_policy.database_secret.policy).Statement[0].Resource == [var.database_secret_arn]
    error_message = "The instance may only read the configured application secret."
  }
}

run "reject_empty_access_list" {
  command = plan

  variables {
    allowed_cidr_blocks = []
  }

  expect_failures = [var.allowed_cidr_blocks]
}

run "reject_unpinned_revision" {
  command = plan

  variables {
    app_revision = "main"
  }

  expect_failures = [var.app_revision]
}

run "reject_invalid_secret_arn" {
  command = plan

  variables {
    database_secret_arn = "not-an-arn"
  }

  expect_failures = [var.database_secret_arn]
}