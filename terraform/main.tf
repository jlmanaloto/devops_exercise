module "vpc" {
  source      = "./modules/vpc"
  environment = var.environment
  cidr_block  = var.vpc_cidr
  az_count    = var.az_count
}

module "ecr" {
  source      = "./modules/ecr"
  repo_name   = "${var.environment}-app-repo"
  environment = var.environment
}

module "alb" {
  source         = "./modules/alb"
  environment    = var.environment
  vpc_id         = module.vpc.vpc_id
  public_subnets = module.vpc.public_subnets
}

module "ecs" {
  source                = "./modules/ecs"
  environment           = var.environment
  aws_region            = var.aws_region
  vpc_id                = module.vpc.vpc_id
  private_subnets       = module.vpc.private_subnets
  target_group_arn      = module.alb.target_group_arn
  alb_security_group_id = module.alb.alb_security_group_id
  container_image       = "${module.ecr.repository_url}:latest"
  new_relic_license_key = var.new_relic_license_key
}
