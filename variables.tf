variable "aws_region" {
  description = "AWS region where the VPC will be created."
  type        = string
  default     = "ap-south-1"
}

variable "vpc_name" {
  description = "Name tag for the VPC."
  type        = string
  default     = "production-vpc"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Availability Zones used in subnet order."
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public tier subnets, aligned with availability_zones."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "public_subnet_names" {
  description = "Name tags for public tier subnets, aligned with public_subnet_cidrs."
  type        = list(string)
  default     = ["public-subnet-1", "public-subnet-2"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private tier subnets, aligned with availability_zones."
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "private_subnet_names" {
  description = "Name tags for private tier subnets, aligned with private_subnet_cidrs."
  type        = list(string)
  default     = ["private-subnet-1", "private-subnet-2"]
}

variable "enable_dns_support" {
  description = "Enable DNS resolution in the VPC."
  type        = bool
  default     = true
}

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in the VPC."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to VPC module resources."
  type        = map(string)
  default = {
    Environment = "production"
    ManagedBy   = "Terraform"
    Phase       = "1"
  }
}
