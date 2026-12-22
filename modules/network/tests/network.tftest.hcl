# Fake AWS: no login, no cost, nothing real is created
mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["us-east-1a", "us-east-1b", "us-east-1c"]
    }
  }

  mock_data "aws_region" {
    defaults = {
      region = "us-east-1"
    }
  }
}

# Inputs used by every test below
variables {
  name       = "test"
  cidr_block = "10.99.0.0/16"
}

run "builds_two_azs_by_default" {
  assert {
    condition     = length(aws_subnet.public) == 2 && length(aws_subnet.private) == 2
    error_message = "Expected 2 public and 2 private subnets by default."
  }

  assert {
    condition     = aws_subnet.private["us-east-1a"].cidr_block == "10.99.10.0/24"
    error_message = "The first private subnet should be 10.99.10.0/24."
  }
}

run "private_subnets_have_no_internet_route" {
  assert {
    condition     = length(aws_route_table.private.route) == 0
    error_message = "Private route table must not have any routes."
  }
}

run "rejects_too_many_azs" {
  command = plan

  variables {
    az_count = 5
  }

  expect_failures = [var.az_count]
}

run "rejects_bad_cidr" {
  command = plan

  variables {
    cidr_block = "not-a-cidr"
  }

  expect_failures = [var.cidr_block]
}
