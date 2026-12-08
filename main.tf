module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.9.0"

  name = var.vpc_name
  cidr = var.vpc_cidr
  azs  = var.availability_zones

  public_subnets      = var.public_subnet_cidrs
  public_subnet_names = var.public_subnet_names
  private_subnets      = var.private_subnet_cidrs
  private_subnet_names = var.private_subnet_names

  enable_dns_support   = var.enable_dns_support
  enable_dns_hostnames = var.enable_dns_hostnames

  # Gateways are intentionally excluded in Phase 1.
  create_igw                            = false
  enable_nat_gateway                    = false
  enable_vpn_gateway                    = false
  enable_vpn_gateway_route_propagation = false
  enable_dhcp_options                   = false

  # Do not manage or create additional default network controls.
  manage_default_network_acl    = false
  manage_default_route_table    = false
  manage_default_security_group = false

  # No flow logs, egress-only gateway, or other optional facilities.
  enable_flow_log                       = false
  create_egress_only_igw                = false
  create_database_subnet_group          = false
  create_elasticache_subnet_group       = false
  create_redshift_subnet_group          = false
  create_elasticache_subnet_route_table = false
  create_redshift_subnet_route_table    = false

  tags = var.tags
}
