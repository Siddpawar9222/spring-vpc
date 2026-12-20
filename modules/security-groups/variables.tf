variable "vpc_id" {
  description = "VPC ID where the security groups will be created."
  type        = string
}

variable "alb_sg_name" {
  description = "Name for the Application Load Balancer security group."
  type        = string
}

variable "ec2_sg_name" {
  description = "Name for the private EC2 application security group."
  type        = string
}

variable "rds_sg_name" {
  description = "Name for the PostgreSQL RDS security group."
  type        = string
}

variable "allow_alb_http" {
  description = "Whether to allow inbound TCP 80 on the ALB."
  type        = bool
}

variable "app_port" {
  description = "TCP port on which Nginx on EC2 receives traffic from the ALB."
  type        = number
}

variable "db_port" {
  description = "TCP port on which PostgreSQL RDS listens."
  type        = number
}

variable "tags" {
  description = "Tags applied to security group resources."
  type        = map(string)
}
