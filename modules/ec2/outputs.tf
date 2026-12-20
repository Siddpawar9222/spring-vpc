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
