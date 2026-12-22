variable "alb_name" {
  description = "Name of the internet-facing Application Load Balancer."
  type        = string
}

variable "target_group_name" {
  description = "Name of the ALB target group for EC2 instances."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where the ALB target group is created."
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs across two Availability Zones for the ALB."
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "Security group ID attached to the ALB."
  type        = string
}

variable "app_port" {
  description = "Port on which EC2 instances (Nginx) receive traffic from the ALB."
  type        = number
  default     = 80
}

variable "tags" {
  description = "Tags applied to ALB resources."
  type        = map(string)
}
