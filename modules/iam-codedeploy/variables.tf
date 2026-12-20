variable "codedeploy_service_role_name" {
  description = "Name of the IAM service role for AWS CodeDeploy."
  type        = string
}

variable "tags" {
  description = "Tags applied to CodeDeploy IAM resources."
  type        = map(string)
}
