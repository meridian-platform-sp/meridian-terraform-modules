# Fake AWS: no login, no cost, nothing real is created
mock_provider "aws" {
  mock_resource "aws_db_instance" {
    defaults = {
      master_user_secret = [{
        secret_arn    = "arn:aws:secretsmanager:us-east-1:123456789012:secret:test"
        secret_status = "active"
        kms_key_id    = "test"
      }]
    }
  }
}

# Inputs used by every test below
variables {
  name                    = "test"
  vpc_id                  = "vpc-test"
  private_subnet_ids      = ["subnet-private-a", "subnet-private-b"]
  allowed_security_groups = { app = "sg-app" }
}

run "database_is_private" {
  assert {
    condition     = aws_db_instance.this.publicly_accessible == false
    error_message = "The database must never have a public address."
  }

  assert {
    condition     = toset(aws_db_subnet_group.this.subnet_ids) == toset(var.private_subnet_ids)
    error_message = "The database must sit in the private subnets."
  }
}

run "only_the_app_can_connect" {
  assert {
    condition     = aws_vpc_security_group_ingress_rule.db_in["app"].referenced_security_group_id == "sg-app"
    error_message = "The database must accept the app's security group."
  }

  assert {
    condition     = alltrue([for r in aws_vpc_security_group_ingress_rule.db_in : r.cidr_ipv4 == null])
    error_message = "The database must not be open to an IP range."
  }
}

run "encrypted_with_aws_managed_password" {
  assert {
    condition     = aws_db_instance.this.storage_encrypted
    error_message = "Storage must be encrypted."
  }

  assert {
    condition     = aws_db_instance.this.manage_master_user_password
    error_message = "AWS must manage the password, so it never lands in code or state."
  }
}

run "protected_by_default" {
  assert {
    condition     = aws_db_instance.this.deletion_protection && !aws_db_instance.this.skip_final_snapshot
    error_message = "Deletion protection and a final snapshot must be on unless switched off."
  }
}

run "rejects_oversized_disk" {
  command = plan

  variables {
    storage_gb = 5000
  }

  expect_failures = [var.storage_gb]
}
