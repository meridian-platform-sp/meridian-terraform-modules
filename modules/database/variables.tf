variable "name" {
  description = "Name prefix for every database resource, e.g. meridian-dev"
  type        = string
}

variable "vpc_id" {
  description = "VPC to build in (from the network module)"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnets for the database (at least 2)"
  type        = list(string)
}

variable "allowed_security_groups" {
  description = "Who may connect: a label and a security group ID, e.g. { app = \"sg-123\" }"
  type        = map(string)
}

variable "instance_class" {
  description = "Database size"
  type        = string
  default     = "db.t4g.micro"
}

variable "storage_gb" {
  description = "Disk size in GB"
  type        = number
  default     = 20

  validation {
    condition     = var.storage_gb >= 20 && var.storage_gb <= 100
    error_message = "storage_gb must be between 20 and 100."
  }
}

variable "multi_az" {
  description = "Keep a standby copy in a second zone. Doubles the cost, meant for prod"
  type        = bool
  default     = false
}

variable "protected" {
  description = "Block deletion and take a final snapshot. Only turn off for throwaway environments"
  type        = bool
  default     = true
}
