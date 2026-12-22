variable "name" {
  description = "Name prefix for every app resource, e.g. meridian-dev"
  type        = string
}

variable "vpc_id" {
  description = "VPC to build in (from the network module)"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnets for the load balancer (at least 2)"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "Private subnets for the servers"
  type        = list(string)
}

variable "instance_type" {
  description = "Server size. Must be an ARM type, e.g. t4g.micro"
  type        = string
  default     = "t4g.micro"
}

variable "instance_count" {
  description = "How many servers to keep running"
  type        = number
  default     = 2

  validation {
    condition     = var.instance_count >= 1 && var.instance_count <= 4
    error_message = "instance_count must be between 1 and 4."
  }
}
