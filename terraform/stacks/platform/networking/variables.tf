variable "project" {
  description = "Project name used in resource names and tags."
  type        = string
}

variable "environment" {
  description = "Environment name used in resource names and tags."
  type        = string
}

variable "region" {
  description = "AWS region where the networking resources are created."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
}

variable "availability_zones" {
  description = "Availability Zones used for subnet placement."
  type        = list(string)
}

variable "public_subnets" {
  description = "IPv4 CIDR blocks for public subnets."
  type        = list(string)
}

variable "private_subnets" {
  description = "IPv4 CIDR blocks for private subnets."
  type        = list(string)
}

variable "database_subnets" {
  description = "IPv4 CIDR blocks for database subnets."
  type        = list(string)
  default     = []
}

variable "enable_nat_gateway" {
  description = "Whether to create NAT gateways for private subnet egress."
  type        = bool
  default     = false
}

variable "single_nat_gateway" {
  description = "Whether to share one NAT gateway across Availability Zones."
  type        = bool
  default     = true
}
