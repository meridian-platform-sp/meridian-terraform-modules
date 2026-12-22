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

## Versions

- Patch (v1.0.1): bug fix, safe to take
- Minor (v1.1.0): new optional feature, safe to take
- Major (v2.0.0): breaking change, read the release notes first
