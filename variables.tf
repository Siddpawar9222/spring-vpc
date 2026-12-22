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

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block (e.g., 10.0.0.0/16)."
  }
}

variable "availability_zones" {
  description = "Availability Zones used in subnet order."
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b"]

  validation {
    condition     = length(var.availability_zones) >= 2 && alltrue([for az in var.availability_zones : length(trimspace(az)) > 0])
    error_message = "Provide at least two non-empty Availability Zones for high availability."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public tier subnets, aligned with availability_zones."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) >= 2 && alltrue([for c in var.public_subnet_cidrs : can(cidrhost(c, 0))])
    error_message = "public_subnet_cidrs must contain at least two valid IPv4 CIDR blocks."
  }
}

variable "public_subnet_names" {
  description = "Name tags for public tier subnets, aligned with public_subnet_cidrs."
  type        = list(string)
  default     = ["public-subnet-1", "public-subnet-2"]

  validation {
    condition     = length(var.public_subnet_names) >= 2 && alltrue([for n in var.public_subnet_names : length(trimspace(n)) > 0])
    error_message = "public_subnet_names must contain at least two non-empty subnet names."
  }
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private tier subnets, aligned with availability_zones."
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]

  validation {
    condition     = length(var.private_subnet_cidrs) >= 2 && alltrue([for c in var.private_subnet_cidrs : can(cidrhost(c, 0))])
    error_message = "private_subnet_cidrs must contain at least two valid IPv4 CIDR blocks."
  }
}

variable "private_subnet_names" {
  description = "Name tags for private tier subnets, aligned with private_subnet_cidrs."
  type        = list(string)
  default     = ["private-subnet-1", "private-subnet-2"]

  validation {
    condition     = length(var.private_subnet_names) >= 2 && alltrue([for n in var.private_subnet_names : length(trimspace(n)) > 0])
    error_message = "private_subnet_names must contain at least two non-empty subnet names."
  }
}

variable "database_subnet_cidrs" {
  description = "CIDR blocks for private database tier subnets, aligned with availability_zones."
  type        = list(string)
  default     = ["10.0.21.0/24", "10.0.22.0/24"]

  validation {
    condition     = length(var.database_subnet_cidrs) >= 2 && alltrue([for c in var.database_subnet_cidrs : can(cidrhost(c, 0))])
    error_message = "database_subnet_cidrs must contain at least two valid IPv4 CIDR blocks."
  }
}

variable "database_subnet_names" {
  description = "Name tags for private database tier subnets, aligned with database_subnet_cidrs."
  type        = list(string)
  default     = ["database-subnet-1", "database-subnet-2"]

  validation {
    condition     = length(var.database_subnet_names) >= 2 && alltrue([for n in var.database_subnet_names : length(trimspace(n)) > 0])
    error_message = "database_subnet_names must contain at least two non-empty subnet names."
  }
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

# -----------------------------------------------------------------------------
# Phase 4: Security Groups & IAM Variables
# -----------------------------------------------------------------------------
variable "alb_sg_name" {
  description = "Name for the Application Load Balancer security group."
  type        = string
  default     = "production-alb-sg"
}

variable "ec2_sg_name" {
  description = "Name for the private EC2 application security group."
  type        = string
  default     = "production-ec2-sg"
}

variable "rds_sg_name" {
  description = "Name for the PostgreSQL RDS security group."
  type        = string
  default     = "production-rds-sg"
}

variable "allow_alb_http" {
  description = "Whether to allow inbound TCP 80 on the ALB for HTTP-to-HTTPS redirection."
  type        = bool
  default     = true
}

variable "app_port" {
  description = "TCP port on which Nginx on EC2 receives traffic from the ALB (Spring Boot runs locally on 8080)."
  type        = number
  default     = 80

  validation {
    condition     = var.app_port >= 1 && var.app_port <= 65535
    error_message = "app_port must be a valid TCP port between 1 and 65535."
  }
}

variable "db_port" {
  description = "TCP port on which PostgreSQL RDS listens."
  type        = number
  default     = 5432

  validation {
    condition     = var.db_port >= 1 && var.db_port <= 65535
    error_message = "db_port must be a valid TCP port between 1 and 65535."
  }
}

variable "ec2_iam_role_name" {
  description = "Name of the IAM role attached to private EC2 instances."
  type        = string
  default     = "production-ec2-role"
}

variable "ec2_instance_profile_name" {
  description = "Name of the EC2 instance profile wrapping the EC2 IAM role."
  type        = string
  default     = "production-ec2-instance-profile"
}

variable "deployment_bucket_name" {
  description = "Name of the S3 bucket holding Spring Boot deployment artifacts (bucket is not created in Phase 4)."
  type        = string
  default     = "production-springboot-deployments"

  validation {
    condition     = length(trimspace(var.deployment_bucket_name)) >= 3
    error_message = "deployment_bucket_name must be a valid S3 bucket name."
  }
}

variable "deployment_artifact_prefix" {
  description = "Object key prefix inside deployment_bucket_name allowed for EC2 read access."
  type        = string
  default     = "*"
}

# -----------------------------------------------------------------------------
# Phase 5: Private EC2 Instance Variables
# -----------------------------------------------------------------------------
variable "ec2_instance_name" {
  description = "Name tag applied to EC2 instances launched by the Auto Scaling Group."
  type        = string
  default     = "production-app-server"
}

variable "ec2_instance_type" {
  description = "EC2 instance type for the private application server."
  type        = string
  default     = "t3.micro"
}

variable "ec2_root_volume_type" {
  description = "EBS volume type for the EC2 root volume."
  type        = string
  default     = "gp3"
}

variable "ec2_root_volume_size" {
  description = "Size of the EC2 root EBS volume in GiB."
  type        = number
  default     = 20

  validation {
    condition     = var.ec2_root_volume_size >= 8
    error_message = "ec2_root_volume_size must be at least 8 GiB."
  }
}

# -----------------------------------------------------------------------------
# RDS PostgreSQL Variables
# -----------------------------------------------------------------------------
variable "db_identifier" {
  description = "Identifier for the RDS PostgreSQL DB instance."
  type        = string
  default     = "production-postgres-db"
}

variable "db_engine_version" {
  description = "PostgreSQL major or minor engine version supported in ap-south-1."
  type        = string
  default     = "16"
}

variable "db_instance_class" {
  description = "RDS DB instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "Allocated storage for RDS in GiB."
  type        = number
  default     = 20

  validation {
    condition     = var.db_allocated_storage >= 20
    error_message = "db_allocated_storage must be at least 20 GiB."
  }
}

variable "db_storage_type" {
  description = "RDS EBS storage type."
  type        = string
  default     = "gp3"
}

variable "db_name" {
  description = "Initial PostgreSQL database name."
  type        = string
  default     = "productiondb"
}

variable "db_username" {
  description = "Master username for the PostgreSQL database."
  type        = string
  default     = "dbadmin"
}

variable "db_backup_retention_period" {
  description = "Number of days to retain automated RDS backups."
  type        = number
  default     = 1

  validation {
    condition     = var.db_backup_retention_period >= 0 && var.db_backup_retention_period <= 35
    error_message = "db_backup_retention_period must be between 0 and 35 days."
  }
}

# -----------------------------------------------------------------------------
# CI/CD (GitHub OIDC, CodeDeploy, CloudWatch) Variables
# -----------------------------------------------------------------------------
variable "create_github_oidc_provider" {
  description = "Whether to create the GitHub OIDC provider in IAM (set false if already present in this AWS account)."
  type        = bool
  default     = true
}

variable "github_org" {
  description = "GitHub organization or username that owns the backend and frontend repositories."
  type        = string
  default     = "REPLACE_WITH_GITHUB_ORG"
}

variable "github_backend_repo" {
  description = "GitHub repository name (without org) for the Spring Boot backend."
  type        = string
  default     = "REPLACE_WITH_BACKEND_REPO"
}

variable "github_frontend_repo" {
  description = "GitHub repository name (without org) for the React frontend."
  type        = string
  default     = "REPLACE_WITH_FRONTEND_REPO"
}

variable "github_deploy_branch" {
  description = "Git branch allowed to trigger production deployments via OIDC."
  type        = string
  default     = "main"
}

variable "codedeploy_service_role_name" {
  description = "Name of the IAM service role for AWS CodeDeploy."
  type        = string
  default     = "production-codedeploy-service-role"
}

variable "codedeploy_backend_app_name" {
  description = "AWS CodeDeploy application name for the backend."
  type        = string
  default     = "production-backend"
}

variable "codedeploy_frontend_app_name" {
  description = "AWS CodeDeploy application name for the frontend."
  type        = string
  default     = "production-frontend"
}

variable "codedeploy_backend_deployment_group_name" {
  description = "AWS CodeDeploy deployment group name for the backend."
  type        = string
  default     = "production-backend-deployment-group"
}

variable "codedeploy_frontend_deployment_group_name" {
  description = "AWS CodeDeploy deployment group name for the frontend."
  type        = string
  default     = "production-frontend-deployment-group"
}

variable "log_retention_days" {
  description = "Retention period in days for CloudWatch Log Groups."
  type        = number
  default     = 30
}

variable "cloudwatch_log_group_names" {
  description = "CloudWatch Log Group names that EC2 CloudWatch Agent writes to."
  type        = list(string)
  default = [
    "/production/ec2/system",
    "/production/app/spring-boot",
    "/production/nginx/access",
    "/production/nginx/error",
    "/production/codedeploy/agent"
  ]
}

# -----------------------------------------------------------------------------
# ALB & Auto Scaling Group Variables
# -----------------------------------------------------------------------------
variable "alb_name" {
  description = "Name of the internet-facing Application Load Balancer."
  type        = string
  default     = "production-alb"
}

variable "alb_target_group_name" {
  description = "Name of the ALB target group for the application."
  type        = string
  default     = "production-app-tg"
}

variable "asg_min_size" {
  description = "Minimum number of instances in the Auto Scaling Group."
  type        = number
  default     = 2
}

variable "asg_desired_capacity" {
  description = "Desired number of instances in the Auto Scaling Group."
  type        = number
  default     = 2
}

variable "asg_max_size" {
  description = "Maximum number of instances in the Auto Scaling Group."
  type        = number
  default     = 4
}

variable "asg_health_check_type" {
  description = "ASG health check type (EC2 during initial bootstrap before first deploy; ELB once app is deployed)."
  type        = string
  default     = "EC2"
}

variable "asg_health_check_grace_period" {
  description = "Seconds to wait after instance launch before ELB health checks apply."
  type        = number
  default     = 300
}

variable "asg_instance_warmup" {
  description = "Estimated instance warmup time in seconds for scaling and instance refresh."
  type        = number
  default     = 180
}

variable "asg_target_cpu" {
  description = "Target average CPU utilization percentage for ASG target tracking scaling."
  type        = number
  default     = 60
}
