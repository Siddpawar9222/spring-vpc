variable "name_prefix" {
  description = "Naming prefix for the Launch Template, Auto Scaling Group, and scaling policy."
  type        = string
}

variable "ec2_instance_name" {
  description = "Name tag applied to EC2 instances launched by the Auto Scaling Group."
  type        = string
}

variable "ec2_instance_type" {
  description = "EC2 instance type for ASG instances."
  type        = string
}

variable "iam_instance_profile" {
  description = "Existing IAM instance profile name attached to ASG instances."
  type        = string
}

variable "vpc_security_group_ids" {
  description = "List of security group IDs attached to ASG instances."
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "Private application subnet IDs across both Availability Zones."
  type        = list(string)
}

variable "target_group_arn" {
  description = "ARN of the ALB target group attached to the Auto Scaling Group."
  type        = string
}

variable "user_data_path" {
  description = "Path to the external User Data provisioning script."
  type        = string
}

variable "ec2_root_volume_type" {
  description = "EBS volume type for the root block device."
  type        = string
}

variable "ec2_root_volume_size" {
  description = "Size of the root EBS volume in GiB."
  type        = number
}

variable "rds_secret_arn" {
  description = "ARN of the RDS-managed Secrets Manager secret (non-secret pointer written to rds.conf)."
  type        = string
}

variable "rds_endpoint" {
  description = "RDS PostgreSQL endpoint (host:port) written to rds.conf."
  type        = string
}

variable "rds_db_name" {
  description = "PostgreSQL database name written to rds.conf."
  type        = string
}

variable "asg_min_size" {
  description = "Minimum number of EC2 instances in the Auto Scaling Group."
  type        = number
  default     = 2
}

variable "asg_desired_capacity" {
  description = "Desired number of EC2 instances in the Auto Scaling Group."
  type        = number
  default     = 2
}

variable "asg_max_size" {
  description = "Maximum number of EC2 instances in the Auto Scaling Group."
  type        = number
  default     = 4
}

# IMP :: To void  termination of ec2 instances automatically(egg and Chicken problem) during first deploy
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
  description = "Target average CPU utilization percentage for target tracking scaling."
  type        = number
  default     = 60
}

variable "tags" {
  description = "Tags applied to Launch Template and ASG resources."
  type        = map(string)
}
