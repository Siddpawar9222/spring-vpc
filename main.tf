module "network" {
  source = "./modules/vpc"

  aws_region            = var.aws_region
  vpc_name              = var.vpc_name
  vpc_cidr              = var.vpc_cidr
  availability_zones    = var.availability_zones
  public_subnet_cidrs   = var.public_subnet_cidrs
  public_subnet_names   = var.public_subnet_names
  private_subnet_cidrs  = var.private_subnet_cidrs
  private_subnet_names  = var.private_subnet_names
  database_subnet_cidrs = var.database_subnet_cidrs
  database_subnet_names = var.database_subnet_names
  enable_dns_support    = var.enable_dns_support
  enable_dns_hostnames  = var.enable_dns_hostnames
  tags                  = var.tags
}

module "security_groups" {
  source = "./modules/security-groups"

  vpc_id         = module.network.vpc_id
  alb_sg_name    = var.alb_sg_name
  ec2_sg_name    = var.ec2_sg_name
  rds_sg_name    = var.rds_sg_name
  allow_alb_http = var.allow_alb_http
  app_port       = var.app_port
  db_port        = var.db_port
  tags           = var.tags
}

module "s3" {
  source = "./modules/s3"

  deployment_bucket_name = var.deployment_bucket_name
  tags                   = var.tags
}

module "iam" {
  source = "./modules/iam"

  aws_region                 = var.aws_region
  ec2_iam_role_name          = var.ec2_iam_role_name
  ec2_instance_profile_name  = var.ec2_instance_profile_name
  deployment_bucket_arn      = module.s3.deployment_bucket_arn
  deployment_artifact_prefix = var.deployment_artifact_prefix
  rds_master_user_secret_arn = module.rds.rds_master_user_secret_arn
  cloudwatch_log_group_names = var.cloudwatch_log_group_names
  tags                       = var.tags
}

module "ec2" {
  source = "./modules/ec2"

  ec2_instance_name      = var.ec2_instance_name
  ec2_instance_type      = var.ec2_instance_type
  subnet_id              = module.network.private_subnet_ids[0]
  vpc_security_group_ids = [module.security_groups.ec2_security_group_id]
  iam_instance_profile   = module.iam.ec2_instance_profile_name
  user_data_path         = "${path.module}/scripts/user-data.sh"
  ec2_root_volume_type   = var.ec2_root_volume_type
  ec2_root_volume_size   = var.ec2_root_volume_size
  tags                   = var.tags
}

module "rds" {
  source = "./modules/rds"

  db_identifier              = var.db_identifier
  db_engine_version          = var.db_engine_version
  db_instance_class          = var.db_instance_class
  db_allocated_storage       = var.db_allocated_storage
  db_storage_type            = var.db_storage_type
  db_name                    = var.db_name
  db_username                = var.db_username
  db_port                    = var.db_port
  db_subnet_group_name       = module.network.database_subnet_group_name
  vpc_security_group_ids     = [module.security_groups.rds_security_group_id]
  db_backup_retention_period = var.db_backup_retention_period
  tags                       = var.tags
}

module "cloudwatch" {
  source = "./modules/cloudwatch"

  name_prefix        = "production"
  log_retention_days = var.log_retention_days
  ec2_instance_id    = module.ec2.ec2_instance_id
  rds_identifier     = module.rds.rds_identifier
  tags               = var.tags
}

module "iam_codedeploy" {
  source = "./modules/iam-codedeploy"

  codedeploy_service_role_name = var.codedeploy_service_role_name
  tags                         = var.tags
}

module "codedeploy" {
  source = "./modules/codedeploy"

  backend_app_name               = var.codedeploy_backend_app_name
  frontend_app_name              = var.codedeploy_frontend_app_name
  backend_deployment_group_name  = var.codedeploy_backend_deployment_group_name
  frontend_deployment_group_name = var.codedeploy_frontend_deployment_group_name
  codedeploy_service_role_arn    = module.iam_codedeploy.codedeploy_service_role_arn
  target_ec2_name_tag            = var.ec2_instance_name
  target_ec2_env_tag             = lookup(var.tags, "Environment", "production")
  rollback_alarm_names           = [module.cloudwatch.ec2_status_check_alarm_name]
  tags                           = var.tags
}

module "iam_github_oidc" {
  source = "./modules/iam-github-oidc"

  create_github_oidc_provider   = var.create_github_oidc_provider
  aws_region                    = var.aws_region
  role_name_prefix              = "production"
  github_org                    = var.github_org
  github_backend_repo           = var.github_backend_repo
  github_frontend_repo          = var.github_frontend_repo
  github_deploy_branch          = var.github_deploy_branch
  deployment_bucket_arn         = module.s3.deployment_bucket_arn
  backend_app_name              = module.codedeploy.backend_app_name
  backend_deployment_group_arn  = module.codedeploy.backend_deployment_group_arn
  frontend_app_name             = module.codedeploy.frontend_app_name
  frontend_deployment_group_arn = module.codedeploy.frontend_deployment_group_arn
  tags                          = var.tags
}
