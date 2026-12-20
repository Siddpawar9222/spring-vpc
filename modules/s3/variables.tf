variable "deployment_bucket_name" {
  description = "Base name of the S3 bucket for application deployment artifacts."
  type        = string
}

variable "tags" {
  description = "Tags applied to S3 resources."
  type        = map(string)
}
