module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.9.0"

  name = var.vpc_name
  cidr = var.vpc_cidr
  azs  = var.availability_zones

  public_subnets        = var.public_subnet_cidrs
  public_subnet_names   = var.public_subnet_names
  private_subnets       = var.private_subnet_cidrs
  private_subnet_names  = var.private_subnet_names
  database_subnets      = var.database_subnet_cidrs
  database_subnet_names = var.database_subnet_names

  enable_dns_support   = var.enable_dns_support
  enable_dns_hostnames = var.enable_dns_hostnames

  # Internet Gateway and public default route; auto-assign public IP disabled.
  create_igw                           = true
  create_public_internet_gateway_route = true
  map_public_ip_on_launch              = false

  igw_tags = {
    Name = "${var.vpc_name}-igw"
  }

  # Single shared NAT Gateway (with 1 EIP) in the first public subnet for private outbound traffic.
  enable_nat_gateway     = true
  single_nat_gateway     = true
  one_nat_gateway_per_az = false

  nat_eip_names     = ["${var.vpc_name}-nat-eip"]
  nat_gateway_names = ["${var.vpc_name}-nat-gw"]

  # Single shared route tables for public and private subnets.
  create_multiple_public_route_tables = false

  public_route_table_tags = {
    Name = "${var.vpc_name}-public-rt"
  }

  private_route_table_tags = {
    Name = "${var.vpc_name}-private-rt"
  }

  # Dedicated isolated database subnets, shared route table (local-only), and RDS DB subnet group.
  create_database_subnet_route_table     = true
  create_database_internet_gateway_route = false
  create_database_nat_gateway_route      = false
  create_database_subnet_group           = true
  database_subnet_group_name             = "${var.vpc_name}-db-subnet-group"

  database_route_table_tags = {
    Name = "${var.vpc_name}-database-rt"
  }

  # VPN Gateway and custom DHCP options remain excluded.
  enable_vpn_gateway  = false
  enable_dhcp_options = false

  # Do not manage or create additional default network controls.
  manage_default_network_acl    = false
  manage_default_route_table    = false
  manage_default_security_group = false

  # No flow logs, egress-only gateway, or other optional facilities.
  enable_flow_log                       = false
  create_egress_only_igw                = false
  create_elasticache_subnet_group       = false
  create_redshift_subnet_group          = false
  create_elasticache_subnet_route_table = false
  create_redshift_subnet_route_table    = false

  tags = var.tags
}

# S3 Gateway VPC Endpoint associated with private route tables.
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = module.vpc.vpc_id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = module.vpc.private_route_table_ids

  tags = merge(var.tags, {
    Name = "${var.vpc_name}-s3-gateway-endpoint"
  })
}
