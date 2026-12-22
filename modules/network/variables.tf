variable "name" {
  description = "Name prefix for every network resource, e.g. meridian-dev"
  type        = string
}

variable "cidr_block" {
  description = "IPv4 range for the whole VPC, e.g. 10.10.0.0/16"
  type        = string

  validation {
    condition     = can(cidrhost(var.cidr_block, 0))
    error_message = "cidr_block must be a valid IPv4 CIDR, e.g. 10.10.0.0/16."
  }
}

variable "az_count" {
  description = "How many Availability Zones to spread subnets across"
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "az_count must be 2 or 3."
  }
}
