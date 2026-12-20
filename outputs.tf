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

output "database_subnet_ids" {
  description = "IDs of the private database tier subnets, ordered by availability zone."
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
  description = "Availability Zones used by this VPC."
  value       = module.vpc.azs
}

# -----------------------------------------------------------------------------
# Phase 4: Security Groups & IAM Outputs
# -----------------------------------------------------------------------------
output "alb_security_group_id" {
  description = "ID of the Application Load Balancer security group."
  value       = aws_security_group.alb.id
}

output "ec2_security_group_id" {
  description = "ID of the private EC2 application security group."
  value       = aws_security_group.ec2.id
}

output "rds_security_group_id" {
  description = "ID of the PostgreSQL RDS security group."
  value       = aws_security_group.rds.id
}

output "ec2_iam_role_arn" {
  description = "ARN of the IAM role for private EC2 instances."
  value       = aws_iam_role.ec2.arn
}

output "ec2_iam_role_name" {
  description = "Name of the IAM role for private EC2 instances."
  value       = aws_iam_role.ec2.name
}

output "ec2_instance_profile_name" {
  description = "Name of the EC2 instance profile."
  value       = aws_iam_instance_profile.ec2.name
}

# -----------------------------------------------------------------------------
# Phase 5: Private EC2 Instance Outputs
# -----------------------------------------------------------------------------
output "ec2_instance_id" {
  description = "ID of the private EC2 application server."
  value       = aws_instance.app_server_1.id
}

output "ec2_private_ip" {
  description = "Private IPv4 address of the EC2 application server."
  value       = aws_instance.app_server_1.private_ip
}

output "ec2_availability_zone" {
  description = "Availability Zone where the EC2 application server is running."
  value       = aws_instance.app_server_1.availability_zone
}

output "ec2_instance_type" {
  description = "Instance type of the EC2 application server."
  value       = aws_instance.app_server_1.instance_type
}

output "ec2_private_dns" {
  description = "Private DNS name of the EC2 application server."
  value       = aws_instance.app_server_1.private_dns
}

# -----------------------------------------------------------------------------
# S3 Artifact Bucket & S3 Gateway VPC Endpoint Outputs
# -----------------------------------------------------------------------------
output "deployment_bucket_name" {
  description = "Name of the S3 bucket storing application deployment artifacts."
  value       = aws_s3_bucket.deployment_artifacts.id
}

output "deployment_bucket_arn" {
  description = "ARN of the S3 bucket storing application deployment artifacts."
  value       = aws_s3_bucket.deployment_artifacts.arn
}

output "s3_vpc_endpoint_id" {
  description = "ID of the S3 Gateway VPC Endpoint associated with private route tables."
  value       = aws_vpc_endpoint.s3.id
}
