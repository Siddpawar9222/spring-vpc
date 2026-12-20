output "deployment_bucket_name" {
  description = "Name of the S3 bucket storing application deployment artifacts."
  value       = aws_s3_bucket.deployment_artifacts.id
}

output "deployment_bucket_arn" {
  description = "ARN of the S3 bucket storing application deployment artifacts."
  value       = aws_s3_bucket.deployment_artifacts.arn
}
