variable "aws_region" {
  description = "AWS region for VPC endpoint service names."
  type        = string
}

variable "vpc_name" {
  description = "Name tag for the VPC."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
}

variable "availability_zones" {
  description = "Availability Zones used in subnet order."
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public tier subnets."
  type        = list(string)
}

variable "public_subnet_names" {
  description = "Name tags for public tier subnets."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private tier subnets."
  type        = list(string)
}

variable "private_subnet_names" {
  description = "Name tags for private tier subnets."
  type        = list(string)
}

variable "database_subnet_cidrs" {
  description = "CIDR blocks for private database tier subnets."
  type        = list(string)
}

variable "database_subnet_names" {
  description = "Name tags for private database tier subnets."
  type        = list(string)
}

variable "enable_dns_support" {
  description = "Enable DNS resolution in the VPC."
  type        = bool
}

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in the VPC."
  type        = bool
}

variable "tags" {
  description = "Tags applied to VPC resources."
  type        = map(string)
}
