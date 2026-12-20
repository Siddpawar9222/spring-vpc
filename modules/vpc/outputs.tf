output "vpc_id" {
  description = "ID of the VPC."
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "IPv4 CIDR block of the VPC."
  value       = module.vpc.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "IDs of the public tier subnets."
  value       = module.vpc.public_subnets
}

output "private_subnet_ids" {
  description = "IDs of the private tier subnets."
  value       = module.vpc.private_subnets
}

output "database_subnet_ids" {
  description = "IDs of the private database tier subnets."
  value       = module.vpc.database_subnets
}

output "database_subnet_group_name" {
  description = "Name of the RDS DB subnet group."
  value       = module.vpc.database_subnet_group_name
}

output "database_route_table_ids" {
  description = "IDs of the database route tables."
  value       = module.vpc.database_route_table_ids
}

output "availability_zones" {
  description = "Availability Zones used by the VPC."
  value       = module.vpc.azs
}

output "s3_vpc_endpoint_id" {
  description = "ID of the S3 Gateway VPC Endpoint."
  value       = aws_vpc_endpoint.s3.id
}
