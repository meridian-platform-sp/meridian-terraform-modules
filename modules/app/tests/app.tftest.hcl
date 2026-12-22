# Fake AWS: no login, no cost, nothing real is created
mock_provider "aws" {
  mock_resource "aws_lb" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:us-east-1:123456789012:loadbalancer/app/test/1234567890abcdef"
    }
  }

  mock_resource "aws_lb_target_group" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:us-east-1:123456789012:targetgroup/test/1234567890abcdef"
    }
  }

  mock_resource "aws_launch_template" {
    defaults = {
      id = "lt-1234567890abcdef0"
    }
  }
}

# Inputs used by every test below
variables {
  name               = "test"
  vpc_id             = "vpc-test"
  public_subnet_ids  = ["subnet-public-a", "subnet-public-b"]
  private_subnet_ids = ["subnet-private-a", "subnet-private-b"]
}

run "servers_only_accept_the_load_balancer" {
  assert {
    condition     = aws_vpc_security_group_ingress_rule.app_from_alb.referenced_security_group_id == aws_security_group.alb.id
    error_message = "App servers must only accept traffic from the load balancer."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.app_from_alb.cidr_ipv4 == null
    error_message = "App servers must not be open to an IP range."
  }
}

run "servers_run_in_private_subnets" {
  assert {
    condition     = toset(aws_autoscaling_group.app.vpc_zone_identifier) == toset(var.private_subnet_ids)
    error_message = "App servers must run in the private subnets."
  }
}

run "servers_require_imdsv2" {
  assert {
    condition     = aws_launch_template.app.metadata_options[0].http_tokens == "required"
    error_message = "Servers must require IMDSv2."
  }
}

run "rejects_too_many_servers" {
  command = plan

  variables {
    instance_count = 50
  }

  expect_failures = [var.instance_count]
}
