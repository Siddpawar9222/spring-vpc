provider "aws" {
  region = var.aws_region

  # Authentication comes from the AWS CLI profile or standard AWS environment
  # variables. Do not put access keys in Terraform configuration.
}
