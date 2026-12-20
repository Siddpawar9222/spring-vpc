output "rds_identifier" {
  description = "Identifier of the RDS PostgreSQL instance."
  value       = aws_db_instance.postgres.identifier
}

output "rds_endpoint" {
  description = "Connection endpoint (host:port) for the RDS PostgreSQL instance."
  value       = aws_db_instance.postgres.endpoint
}

output "rds_address" {
  description = "Hostname of the RDS PostgreSQL instance."
  value       = aws_db_instance.postgres.address
}

output "rds_port" {
  description = "Port on which the RDS PostgreSQL instance accepts connections."
  value       = aws_db_instance.postgres.port
}

output "rds_db_name" {
  description = "Initial database name created in the RDS PostgreSQL instance."
  value       = aws_db_instance.postgres.db_name
}

output "rds_master_user_secret_arn" {
  description = "ARN of the AWS Secrets Manager secret storing the RDS-managed master password."
  value       = try(aws_db_instance.postgres.master_user_secret[0].secret_arn, null)
}
