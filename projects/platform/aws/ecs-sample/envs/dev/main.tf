locals {
  # The 5 Spring Boot services. Each entry is passed into a generic instance
  # of modules/ecs-service. Shared knobs (cpu/memory/desired_count/autoscaling)
  # come from variables above and apply uniformly; add per-service keys here
  # (e.g. a custom `cpu = 512` override) if a given service needs to diverge.
  services = {
    order-service = {
      path_pattern = "/orders/*"
      priority     = 10
    }
    inventory-service = {
      path_pattern = "/inventory/*"
      priority     = 20
    }
    payment-service = {
      path_pattern = "/payments/*"
      priority     = 30
    }
    notification-service = {
      path_pattern = "/notifications/*"
      priority     = 40
    }
    gateway-service = {
      path_pattern = "/gateway/*"
      priority     = 50
    }
  }
}

# ---------------------------------------------------------------------------
# Networking
# ---------------------------------------------------------------------------

module "vpc" {
  source = "../../modules/vpc"

  name       = var.name_prefix
  cidr_block = var.vpc_cidr_block
  azs        = var.azs

  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs

  create_nat_gateway = var.create_nat_gateway
  single_nat_gateway = var.single_nat_gateway

  tags = var.tags
}

# ---------------------------------------------------------------------------
# ECS cluster + ALB
# ---------------------------------------------------------------------------

module "ecs_cluster" {
  source = "../../modules/ecs-cluster"

  name              = var.name_prefix
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids

  enable_container_insights = var.enable_container_insights
  certificate_arn           = var.alb_certificate_arn
  allowed_ingress_cidrs     = var.alb_allowed_ingress_cidrs

  tags = var.tags
}

# ---------------------------------------------------------------------------
# Spring Boot services (5x generic ecs-service module, one per entry in
# local.services)
# ---------------------------------------------------------------------------

module "services" {
  source   = "../../modules/ecs-service"
  for_each = local.services

  service_name = each.key
  cluster_id   = module.ecs_cluster.cluster_id
  cluster_name = module.ecs_cluster.cluster_name

  vpc_id                 = module.vpc.vpc_id
  private_subnet_ids     = module.vpc.private_subnet_ids
  alb_security_group_id  = module.ecs_cluster.alb_security_group_id
  listener_arn           = module.ecs_cluster.primary_listener_arn
  path_pattern           = each.value.path_pattern
  listener_rule_priority = each.value.priority

  cpu           = var.service_cpu
  memory        = var.service_memory
  desired_count = var.service_desired_count

  enable_autoscaling = var.enable_service_autoscaling
  min_capacity       = var.service_min_capacity
  max_capacity       = var.service_max_capacity

  tags = var.tags
}

# ---------------------------------------------------------------------------
# Standalone EC2 instance (for workloads that don't fit ECS well)
# ---------------------------------------------------------------------------

module "ec2_instance" {
  source = "../../modules/ec2-instance"

  create = var.enable_ec2_instance

  name          = "${var.name_prefix}-worker"
  ami_id        = var.ec2_ami_id
  instance_type = var.ec2_instance_type

  vpc_id    = module.vpc.vpc_id
  subnet_id = length(module.vpc.private_subnet_ids) > 0 ? module.vpc.private_subnet_ids[0] : module.vpc.public_subnet_ids[0]

  tags = var.tags
}
