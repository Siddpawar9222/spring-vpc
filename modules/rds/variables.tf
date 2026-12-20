variable "db_identifier" {
  description = "Identifier for the RDS PostgreSQL DB instance."
  type        = string
}

variable "db_engine_version" {
  description = "PostgreSQL engine version (major or full version supported in the region)."
  type        = string
}

variable "db_instance_class" {
  description = "RDS instance class."
  type        = string
}

variable "db_allocated_storage" {
  description = "Allocated storage size in GiB."
  type        = number
}

variable "db_storage_type" {
  description = "EBS storage type for RDS (e.g., gp3)."
  type        = string
}

variable "db_name" {
  description = "Initial PostgreSQL database name."
  type        = string
}

variable "db_username" {
  description = "Master username for the PostgreSQL database."
  type        = string
}

variable "db_port" {
  description = "TCP port on which PostgreSQL listens."
  type        = number
}

variable "db_subnet_group_name" {
  description = "Existing RDS DB subnet group name."
  type        = string
}

variable "vpc_security_group_ids" {
  description = "List of VPC security group IDs attached to the RDS instance."
  type        = list(string)
}

variable "db_backup_retention_period" {
  description = "Number of days to retain automated backups."
  type        = number
}

variable "tags" {
  description = "Tags applied to the RDS instance."
  type        = map(string)
}
