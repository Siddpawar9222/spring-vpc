# -----------------------------------------------------------------------------
# VPC & Networking Outputs
# -----------------------------------------------------------------------------
output "vpc_id" {
  description = "ID of the production VPC."
  value       = module.network.vpc_id
}

output "vpc_cidr_block" {
  description = "IPv4 CIDR block of the VPC."
  value       = module.network.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "IDs of the public tier subnets, ordered by availability zone."
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private tier subnets, ordered by availability zone."
  value       = module.network.private_subnet_ids
}

output "database_subnet_ids" {
  description = "IDs of the private database tier subnets, ordered by availability zone."
  value       = module.network.database_subnet_ids
}

output "database_subnet_group_name" {
  description = "Name of the RDS DB subnet group."
  value       = module.network.database_subnet_group_name
}

output "database_route_table_ids" {
  description = "IDs of the database route tables."
  value       = module.network.database_route_table_ids
}

output "availability_zones" {
  description = "Availability Zones used by this VPC."
  value       = module.network.availability_zones
}

output "s3_vpc_endpoint_id" {
  description = "ID of the S3 Gateway VPC Endpoint associated with private route tables."
  value       = module.network.s3_vpc_endpoint_id
}

# -----------------------------------------------------------------------------
# Security Groups & IAM Outputs
# -----------------------------------------------------------------------------
output "alb_security_group_id" {
  description = "ID of the Application Load Balancer security group."
  value       = module.security_groups.alb_security_group_id
}

output "ec2_security_group_id" {
  description = "ID of the private EC2 application security group."
  value       = module.security_groups.ec2_security_group_id
}

output "rds_security_group_id" {
  description = "ID of the PostgreSQL RDS security group."
  value       = module.security_groups.rds_security_group_id
}

output "ec2_iam_role_arn" {
  description = "ARN of the IAM role for private EC2 instances."
  value       = module.iam.ec2_iam_role_arn
}

output "ec2_iam_role_name" {
  description = "Name of the IAM role for private EC2 instances."
  value       = module.iam.ec2_iam_role_name
}

output "ec2_instance_profile_name" {
  description = "Name of the EC2 instance profile."
  value       = module.iam.ec2_instance_profile_name
}

# -----------------------------------------------------------------------------
# Private EC2 Instance Outputs
# -----------------------------------------------------------------------------
output "ec2_instance_id" {
  description = "ID of the private EC2 application server."
  value       = module.ec2.ec2_instance_id
}

output "ec2_private_ip" {
  description = "Private IPv4 address of the EC2 application server."
  value       = module.ec2.ec2_private_ip
}

output "ec2_availability_zone" {
  description = "Availability Zone where the EC2 application server is running."
  value       = module.ec2.ec2_availability_zone
}

output "ec2_instance_type" {
  description = "Instance type of the EC2 application server."
  value       = module.ec2.ec2_instance_type
}

output "ec2_private_dns" {
  description = "Private DNS name of the EC2 application server."
  value       = module.ec2.ec2_private_dns
}

# -----------------------------------------------------------------------------
# S3 Artifact Bucket Outputs
# -----------------------------------------------------------------------------
output "deployment_bucket_name" {
  description = "Name of the S3 bucket storing application deployment artifacts."
  value       = module.s3.deployment_bucket_name
}

output "deployment_bucket_arn" {
  description = "ARN of the S3 bucket storing application deployment artifacts."
  value       = module.s3.deployment_bucket_arn
}

# -----------------------------------------------------------------------------
# RDS PostgreSQL Outputs
# -----------------------------------------------------------------------------
output "rds_identifier" {
  description = "Identifier of the RDS PostgreSQL instance."
  value       = module.rds.rds_identifier
}

output "rds_endpoint" {
  description = "Connection endpoint (host:port) for the RDS PostgreSQL instance."
  value       = module.rds.rds_endpoint
}

output "rds_address" {
  description = "Hostname of the RDS PostgreSQL instance."
  value       = module.rds.rds_address
}

output "rds_port" {
  description = "Port on which the RDS PostgreSQL instance accepts connections."
  value       = module.rds.rds_port
}

output "rds_db_name" {
  description = "Initial database name created in the RDS PostgreSQL instance."
  value       = module.rds.rds_db_name
}

output "rds_master_user_secret_arn" {
  description = "ARN of the AWS Secrets Manager secret storing the RDS-managed master password."
  value       = module.rds.rds_master_user_secret_arn
}

# -----------------------------------------------------------------------------
# CI/CD (CodeDeploy, GitHub OIDC, CloudWatch) Outputs
# -----------------------------------------------------------------------------
output "github_backend_role_arn" {
  description = "IAM Role ARN for the backend GitHub Actions workflow (AWS_ROLE_ARN)."
  value       = module.iam_github_oidc.github_backend_role_arn
}

output "github_frontend_role_arn" {
  description = "IAM Role ARN for the frontend GitHub Actions workflow (AWS_ROLE_ARN)."
  value       = module.iam_github_oidc.github_frontend_role_arn
}

output "codedeploy_service_role_arn" {
  description = "ARN of the AWS CodeDeploy service role."
  value       = module.iam_codedeploy.codedeploy_service_role_arn
}

output "codedeploy_backend_app_name" {
  description = "CodeDeploy backend application name."
  value       = module.codedeploy.backend_app_name
}

output "codedeploy_backend_deployment_group_name" {
  description = "CodeDeploy backend deployment group name."
  value       = module.codedeploy.backend_deployment_group_name
}

output "codedeploy_frontend_app_name" {
  description = "CodeDeploy frontend application name."
  value       = module.codedeploy.frontend_app_name
}

output "codedeploy_frontend_deployment_group_name" {
  description = "CodeDeploy frontend deployment group name."
  value       = module.codedeploy.frontend_deployment_group_name
}

output "sns_alerts_topic_arn" {
  description = "ARN of the SNS topic for CloudWatch alarms."
  value       = module.cloudwatch.sns_alerts_topic_arn
}
