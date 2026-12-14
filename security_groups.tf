# -----------------------------------------------------------------------------
# Application Load Balancer Security Group
# -----------------------------------------------------------------------------
resource "aws_security_group" "alb" {
  name        = var.alb_sg_name
  description = "Security group for the production Application Load Balancer."
  vpc_id      = module.vpc.vpc_id

  tags = merge(var.tags, {
    Name = var.alb_sg_name
  })
}

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow inbound HTTPS traffic from the internet."
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"

  tags = merge(var.tags, {
    Name = "${var.alb_sg_name}-https-in"
  })
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  count = var.allow_alb_http ? 1 : 0

  security_group_id = aws_security_group.alb.id
  description       = "Allow inbound HTTP traffic from the internet for HTTP-to-HTTPS redirection."
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"

  tags = merge(var.tags, {
    Name = "${var.alb_sg_name}-http-in"
  })
}

resource "aws_vpc_security_group_egress_rule" "alb_to_ec2" {
  security_group_id            = aws_security_group.alb.id
  description                  = "Forward application traffic from ALB to private EC2 instances."
  referenced_security_group_id = aws_security_group.ec2.id
  from_port                    = var.app_port
  to_port                      = var.app_port
  ip_protocol                  = "tcp"

  tags = merge(var.tags, {
    Name = "${var.alb_sg_name}-to-ec2"
  })
}

# -----------------------------------------------------------------------------
# EC2 Application Security Group
# -----------------------------------------------------------------------------
resource "aws_security_group" "ec2" {
  name        = var.ec2_sg_name
  description = "Security group for private Spring Boot EC2 instances."
  vpc_id      = module.vpc.vpc_id

  tags = merge(var.tags, {
    Name = var.ec2_sg_name
  })
}

resource "aws_vpc_security_group_ingress_rule" "ec2_from_alb" {
  security_group_id            = aws_security_group.ec2.id
  description                  = "Allow application traffic only from the ALB security group."
  referenced_security_group_id = aws_security_group.alb.id # Instead of allowing every IP address to access EC2, we allow traffic from the ALB's security group.
  from_port                    = var.app_port
  to_port                      = var.app_port
  ip_protocol                  = "tcp"

  tags = merge(var.tags, {
    Name = "${var.ec2_sg_name}-from-alb"
  })
}

resource "aws_vpc_security_group_egress_rule" "ec2_to_rds" {
  security_group_id            = aws_security_group.ec2.id
  description                  = "Allow outbound PostgreSQL connections to the RDS security group."
  referenced_security_group_id = aws_security_group.rds.id
  from_port                    = var.db_port
  to_port                      = var.db_port
  ip_protocol                  = "tcp"

  tags = merge(var.tags, {
    Name = "${var.ec2_sg_name}-to-rds"
  })
}

resource "aws_vpc_security_group_egress_rule" "ec2_https_out" {
  security_group_id = aws_security_group.ec2.id
  description       = "Allow outbound HTTPS via NAT Gateway for OS updates, SSM Session Manager, S3 artifacts, and AWS APIs."
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"

  tags = merge(var.tags, {
    Name = "${var.ec2_sg_name}-https-out"
  })
}

resource "aws_vpc_security_group_egress_rule" "ec2_http_out" {
  security_group_id = aws_security_group.ec2.id
  description       = "Allow outbound HTTP traffic"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"

  tags = merge(var.tags, {
    Name = "${var.ec2_sg_name}-http-out"
  })
}

# -----------------------------------------------------------------------------
# RDS PostgreSQL Security Group
# -----------------------------------------------------------------------------
resource "aws_security_group" "rds" {
  name        = var.rds_sg_name
  description = "Security group for private PostgreSQL RDS instances."
  vpc_id      = module.vpc.vpc_id

  tags = merge(var.tags, {
    Name = var.rds_sg_name
  })
}

resource "aws_vpc_security_group_ingress_rule" "rds_from_ec2" {
  security_group_id            = aws_security_group.rds.id
  description                  = "Allow PostgreSQL traffic only from private Spring Boot EC2 instances."
  referenced_security_group_id = aws_security_group.ec2.id
  from_port                    = var.db_port
  to_port                      = var.db_port
  ip_protocol                  = "tcp"

  tags = merge(var.tags, {
    Name = "${var.rds_sg_name}-from-ec2"
  })
}

# No egress rules are defined for RDS: AWS security groups are stateful, so
# responses to established EC2 connections are allowed without opening outbound
# initiation from the database tier.
