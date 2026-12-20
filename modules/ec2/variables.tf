variable "ec2_instance_name" {
  description = "Name tag for the private EC2 application server."
  type        = string
}

variable "ec2_instance_type" {
  description = "EC2 instance type for the private application server."
  type        = string
}

variable "subnet_id" {
  description = "Private subnet ID where the EC2 instance is launched."
  type        = string
}

variable "vpc_security_group_ids" {
  description = "List of security group IDs attached to the EC2 instance."
  type        = list(string)
}

variable "iam_instance_profile" {
  description = "IAM instance profile name attached to the EC2 instance."
  type        = string
}

variable "user_data_path" {
  description = "Filesystem path to the User Data provisioning script."
  type        = string
}

variable "ec2_root_volume_type" {
  description = "EBS volume type for the EC2 root volume."
  type        = string
}

variable "ec2_root_volume_size" {
  description = "Size of the EC2 root EBS volume in GiB."
  type        = number
}

variable "tags" {
  description = "Tags applied to EC2 and EBS resources."
  type        = map(string)
}
