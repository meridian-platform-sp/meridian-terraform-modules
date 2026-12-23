# meridian-terraform-modules

Reusable Terraform modules for Meridian Freight.

## network

VPC with public and private subnets across 2 or 3 AZs. Private subnets have no
internet route. Includes a free S3 gateway endpoint.

    module "network" {
      source = "git::https://github.com/meridian-platform-sp/meridian-terraform-modules.git//modules/network?ref=v1.0.0"

      name       = "meridian-dev"
      cidr_block = "10.10.0.0/16"
    }

| Input | Required | Default | Notes |
|---|---|---|---|
| name | yes | | Name prefix for every resource |
| cidr_block | yes | | VPC range, e.g. 10.10.0.0/16 |
| az_count | no | 2 | 2 or 3 |

Outputs: vpc_id, vpc_cidr_block, azs, public_subnet_ids, private_subnet_ids, private_route_table_id

## app

Public load balancer in front of auto-scaling web servers in private subnets.
Costs money while running. Added in v1.1.0.

    module "app" {
      source = "git::https://github.com/meridian-platform-sp/meridian-terraform-modules.git//modules/app?ref=v1.1.0"

      name               = "meridian-dev"
      vpc_id             = module.network.vpc_id
      public_subnet_ids  = module.network.public_subnet_ids
      private_subnet_ids = module.network.private_subnet_ids
    }

| Input | Required | Default | Notes |
|---|---|---|---|
| name | yes | | Name prefix for every resource |
| vpc_id | yes | | From the network module |
| public_subnet_ids | yes | | For the load balancer, at least 2 |
| private_subnet_ids | yes | | For the servers |
| instance_type | no | t4g.micro | Must be an ARM type |
| instance_count | no | 2 | 1 to 4 |

Outputs: url, app_security_group_id

## database

Private PostgreSQL database. Only the security groups you list can connect, and
AWS keeps the password in Secrets Manager. Costs money while running. Added in v1.2.0.

    module "database" {
      source = "git::https://github.com/meridian-platform-sp/meridian-terraform-modules.git//modules/database?ref=v1.2.0"

      name                    = "meridian-dev"
      vpc_id                  = module.network.vpc_id
      private_subnet_ids      = module.network.private_subnet_ids
      allowed_security_groups = { app = module.app.app_security_group_id }
    }

| Input | Required | Default | Notes |
|---|---|---|---|
| name | yes | | Name prefix for every resource |
| vpc_id | yes | | From the network module |
| private_subnet_ids | yes | | At least 2 |
| allowed_security_groups | yes | | Label = security group ID |
| instance_class | no | db.t4g.micro | Database size |
| storage_gb | no | 20 | 20 to 100 |
| multi_az | no | false | Standby copy in a second zone |
| protected | no | true | Blocks deletion, keeps a final snapshot |

Outputs: address, port, database_name, secret_arn

## Versions

- Patch (v1.0.1): bug fix, safe to take
- Minor (v1.1.0): new optional feature, safe to take
- Major (v2.0.0): breaking change, read the release notes first
