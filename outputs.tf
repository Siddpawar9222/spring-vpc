output "vpc_id" {
  description = "ID of the production VPC."
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "IPv4 CIDR block of the VPC."
  value       = module.vpc.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "IDs of the public tier subnets, ordered by availability zone."
  value       = module.vpc.public_subnets
}

output "private_subnet_ids" {
  description = "IDs of the private tier subnets, ordered by availability zone."
  value       = module.vpc.private_subnets
}

output "availability_zones" {
  description = "Availability Zones used by this VPC."
  value       = module.vpc.azs
}
