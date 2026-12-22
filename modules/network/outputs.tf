output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.this.id
}

output "vpc_cidr_block" {
  description = "IPv4 range of the VPC"
  value       = aws_vpc.this.cidr_block
}

output "azs" {
  description = "Availability Zones in use"
  value       = local.azs
}

output "public_subnet_ids" {
  description = "Public subnet IDs (for load balancers)"
  value       = [for s in aws_subnet.public : s.id]
}

output "private_subnet_ids" {
  description = "Private subnet IDs (for app servers and databases)"
  value       = [for s in aws_subnet.private : s.id]
}

output "private_route_table_id" {
  description = "Route table shared by the private subnets"
  value       = aws_route_table.private.id
}
