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
