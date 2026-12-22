# Override defaults here for your environment. Never store AWS credentials here.
aws_region = "ap-south-1"

vpc_name = "production-vpc"
vpc_cidr = "10.0.0.0/16"

availability_zones = ["ap-south-1a", "ap-south-1b"]

public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
public_subnet_names = ["public-subnet-1", "public-subnet-2"]

private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]
private_subnet_names = ["private-subnet-1", "private-subnet-2"]

database_subnet_cidrs = ["10.0.21.0/24", "10.0.22.0/24"]
database_subnet_names = ["database-subnet-1", "database-subnet-2"]

enable_dns_support   = true
enable_dns_hostnames = true

tags = {
  Environment = "production"
  ManagedBy   = "Terraform"
  Phase       = "1"
}

# Phase 4: Security Groups & IAM
alb_sg_name                = "production-alb-sg"
ec2_sg_name                = "production-ec2-sg"
rds_sg_name                = "production-rds-sg"
allow_alb_http             = true
app_port                   = 80
db_port                    = 5432
ec2_iam_role_name          = "production-ec2-role"
ec2_instance_profile_name  = "production-ec2-instance-profile"
deployment_bucket_name     = "production-springboot-deployments"
deployment_artifact_prefix = "*"

# Phase 5: ASG EC2 Instance Configuration
ec2_instance_name    = "production-app-server"
ec2_instance_type    = "t3.micro"
ec2_root_volume_type = "gp3"
ec2_root_volume_size = 20

# RDS PostgreSQL
db_identifier              = "production-postgres-db"
db_engine_version          = "16"
db_instance_class          = "db.t3.micro"
db_allocated_storage       = 20
db_storage_type            = "gp3"
db_name                    = "productiondb"
db_username                = "dbadmin"
db_backup_retention_period = 1

# CI/CD: Replace placeholders with your actual GitHub org/username and repository names before applying.
create_github_oidc_provider               = true
github_org                                = "Siddpawar9222"
github_backend_repo                       = "product-backend"
github_frontend_repo                      = "product-frontend"
github_deploy_branch                      = "master"
codedeploy_service_role_name              = "production-codedeploy-service-role"
codedeploy_backend_app_name               = "production-backend"
codedeploy_frontend_app_name              = "production-frontend"
codedeploy_backend_deployment_group_name  = "production-backend-deployment-group"
codedeploy_frontend_deployment_group_name = "production-frontend-deployment-group"
log_retention_days                        = 30

# ALB & Auto Scaling Group
alb_name                      = "production-alb"
alb_target_group_name         = "production-app-tg"
asg_min_size                  = 2
asg_desired_capacity          = 2
asg_max_size                  = 4
asg_health_check_type         = "EC2"
asg_health_check_grace_period = 300
asg_instance_warmup           = 180
asg_target_cpu                = 60
