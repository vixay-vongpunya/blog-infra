provider "aws" {
  region = var.region
  
}

locals {
  app_config = merge(
    { frontend = var.frontend },
    { backend = var.backend }
  )
}

//this policy is for ec2
module "iam-policy" {
  for_each = local.app_config
  source                          = "../../modules/iam-policy"
  owner                           = var.owner
  environment                     = var.environment
  cost_center                     = var.cost_center
  application                     = "${var.application}-${each.key}"
  iam_policy_json_file            = "../../infra/iam-policies/alb-asg.json"
}

module "alb-sg" {
  for_each = local.app_config
  source                          = "../../modules/security-group"
  region                          = var.region
  tags                            = var.tags
  # name                            = "${var.environment}-${var.application}"
  environment                     = var.environment
  owner                           = var.owner
  cost_center                     = var.cost_center
  application                     = "${var.application}-${each.key}-alb"
  vpc_id                          = var.vpc_id
  ingress_cidr_from_port          = each.value.alb_ingress_cidr_from_port
  ingress_cidr_to_port            = each.value.alb_ingress_cidr_to_port
  ingress_cidr_protocol           = each.value.ingress_cidr_protocol
  ingress_cidr_block              = each.value.alb_ingress_cidr_block
  create_ingress_cidr             = each.value.alb_create_ingress_cidr

  ingress_sg_from_port            = each.value.alb_ingress_sg_from_port
  ingress_sg_to_port              = each.value.alb_ingress_sg_to_port
  ingress_sg_protocol             = each.value.alb_ingress_sg_protocol
  ingress_security_group_ids      = each.value.ingress_security_group_ids
  create_ingress_sg               = each.value.alb_create_ingress_sg

  egress_cidr_from_port           = each.value.alb_egress_cidr_from_port
  egress_cidr_to_port             = each.value.alb_egress_cidr_to_port
  egress_cidr_protocol            = each.value.alb_egress_cidr_protocol
  egress_cidr_block               = each.value.alb_egress_cidr_block
  create_egress_cidr              = each.value.alb_create_egress_cidr

  egress_sg_from_port             = each.value.alb_egress_sg_from_port
  egress_sg_to_port               = each.value.alb_egress_sg_to_port
  egress_sg_protocol              = each.value.alb_egress_sg_protocol
  egress_security_group_ids       = each.value.egress_security_group_ids
  create_egress_sg                = each.value.alb_create_egress_sg
}

module "alb" {
  for_each = local.app_config
  source                          = "../../modules/alb"
  region                          = var.region
  internal                        = each.value.internal
  loadbalancer_type               = each.value.loadbalancer_type
  vpc_id                          = var.vpc_id
  alb_subnets                     = each.value.alb_subnets
  target_group_port               = each.value.target_group_port
  target_group_protocol           = each.value.target_group_protocol
  target_type                     = each.value.target_type
  load_balancing_algorithm        = each.value.load_balancing_algorithm
  health_check_path               = each.value.health_check_path
  health_check_port               = each.value.health_check_port
  health_check_protocol           = each.value.health_check_protocol
  health_check_interval           = each.value.health_check_interval
  health_check_timeout            = each.value.health_check_timeout
  health_check_healthy_threshold  = each.value.health_check_healthy_threshold
  health_check_unhealthy_threshold= each.value.health_check_unhealthy_threshold
  listener_port                   = each.value.listener_port
  listener_protocol               = each.value.listener_protocol
  listener_type                   = each.value.listener_type
  owner                           = var.owner
  environment                     = var.environment
  cost_center                     = var.cost_center
  application                     = "${var.application}-${each.key}"
  security_group_ids              = module.alb-sg[each.key].security_group_ids
}

module "instance-sg" {
  for_each = local.app_config
  source                          = "../../modules/security-group"
  region                          = var.region
  tags                            = var.tags
  # name                            = "${var.environment}-${var.application}"
  environment                     = var.environment
  owner                           = var.owner
  cost_center                     = var.cost_center
  application                     = "${var.application}-${each.key}"
  vpc_id                          = var.vpc_id

  ingress_cidr_from_port          = each.value.ingress_cidr_from_port
  ingress_cidr_to_port            = each.value.ingress_cidr_to_port
  ingress_cidr_protocol           = each.value.ingress_cidr_protocol
  ingress_cidr_block              = each.value.ingress_cidr_block
  create_ingress_cidr             = each.value.create_ingress_cidr

  ingress_sg_from_port            = each.value.ingress_sg_from_port
  ingress_sg_to_port              = each.value.ingress_sg_to_port
  ingress_sg_protocol             = each.value.ingress_sg_protocol
  ingress_security_group_ids      = module.alb-sg[each.key].security_group_ids
  create_ingress_sg               = each.value.create_ingress_sg

  egress_cidr_from_port           = each.value.egress_cidr_from_port
  egress_cidr_to_port             = each.value.egress_cidr_to_port
  egress_cidr_protocol            = each.value.egress_cidr_protocol
  egress_cidr_block               = each.value.egress_cidr_block
  create_egress_cidr              = each.value.create_egress_cidr

  egress_sg_from_port             = each.value.egress_sg_from_port
  egress_sg_to_port               = each.value.egress_sg_to_port
  egress_sg_protocol              = each.value.egress_sg_protocol
  egress_security_group_ids       = module.alb-sg[each.key].security_group_ids
  create_egress_sg                = each.value.create_egress_sg
}

module "asg" {
  for_each = local.app_config
  source                          = "../../modules/asg"
  ami_id                          = var.ami_id
  instance_type                   = var.instance_type
  key_name                        = each.value.key_name
  vpc_id                          = var.vpc_id
  asg_subnets                     = each.value.asg_subnets
  public_access                   = each.value.public_access
  user_data                       = var.user_data
  max_size                        = var.max_size
  min_size                        = var.min_size
  desired_capacity                = var.desired_capacity
  propagate_at_launch             = var.propagate_at_launch
  owner                           = var.owner
  environment                     = var.environment
  cost_center                     = var.cost_center
  application                     = "${var.application}-${each.key}"
  instance_warmup_time            = var.instance_warmup_time
  target_value                    = var.target_value
  alb_target_group_arn            = module.alb[each.key].alb_target_group_arn
  iam_role                        = module.iam-policy[each.key].iam_role
  security_group_ids              = module.instance-sg[each.key].security_group_ids
  tags = {
    Owner                         = var.owner
    Environment                   = var.environment
    Cost_center                   = var.cost_center
    Application                   = var.application
  }
}

