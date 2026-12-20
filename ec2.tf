# -----------------------------------------------------------------------------
# Latest Ubuntu Server 24.04 LTS (Noble Numbat) x86_64 AMI from Canonical
# -----------------------------------------------------------------------------
data "aws_ami" "ubuntu_24_04" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

# -----------------------------------------------------------------------------
# Private Application EC2 Instance (Phase 5)
# -----------------------------------------------------------------------------
resource "aws_instance" "app_server_1" {
  ami                         = data.aws_ami.ubuntu_24_04.id
  instance_type               = var.ec2_instance_type
  subnet_id                   = module.vpc.private_subnets[0]
  vpc_security_group_ids      = [aws_security_group.ec2.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2.name
  associate_public_ip_address = false

  user_data                   = file("${path.module}/scripts/user-data.sh")
  user_data_replace_on_change = true

  root_block_device {
    volume_type           = var.ec2_root_volume_type
    volume_size           = var.ec2_root_volume_size
    encrypted             = true
    delete_on_termination = true
  }

  # Enforce IMDSv2 to protect temporary IAM credentials from SSRF.
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  tags = merge(var.tags, {
    Name = var.ec2_instance_name
  })

  volume_tags = merge(var.tags, {
    Name = "${var.ec2_instance_name}-root"
  })
}
