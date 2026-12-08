# Override defaults here for your environment. Never store AWS credentials here.
aws_region = "ap-south-1"

vpc_name = "production-vpc"
vpc_cidr = "10.0.0.0/16"

availability_zones = ["ap-south-1a", "ap-south-1b"]

public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
public_subnet_names = ["public-subnet-1", "public-subnet-2"]

private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]
private_subnet_names = ["private-subnet-1", "private-subnet-2"]

enable_dns_support   = true
enable_dns_hostnames = true

tags = {
  Environment = "production"
  ManagedBy   = "Terraform"
  Phase       = "1"
}
