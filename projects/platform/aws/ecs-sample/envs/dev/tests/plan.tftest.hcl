# Root-level sanity test: wires vpc + ecs-cluster + 5x ecs-service +
# ec2-instance together and confirms the full plan succeeds with sensible
# resource counts. Plan-only, no real AWS credentials or cost required.

provider "aws" {
  region                      = "us-east-1"
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
  skip_region_validation      = true
}

variables {
  ec2_ami_id = "ami-0123456789abcdef0"
}

# ---------------------------------------------------------------------------
# Defaults: all 5 services, EC2 instance enabled, NAT enabled.
# ---------------------------------------------------------------------------
run "full_stack_plans_cleanly" {
  command = plan

  assert {
    condition     = length(module.services) == 5
    error_message = "Expected exactly 5 ECS services to be planned."
  }

  assert {
    condition     = module.ecs_cluster.cluster_name == "acme-dev"
    error_message = "Expected cluster_name to match default name_prefix."
  }
}

# ---------------------------------------------------------------------------
# Disabling the EC2 instance should not affect the ECS services or VPC.
# ---------------------------------------------------------------------------
run "ec2_instance_disabled" {
  command = plan

  variables {
    enable_ec2_instance = false
  }

  assert {
    condition     = length(module.services) == 5
    error_message = "Expected 5 ECS services regardless of EC2 instance toggle."
  }
}

# ---------------------------------------------------------------------------
# Disabling NAT should still allow the plan to succeed (ECS tasks would lose
# egress in reality, but that's a deployment-time concern, not a plan error).
# ---------------------------------------------------------------------------
run "nat_disabled" {
  command = plan

  variables {
    create_nat_gateway = false
  }

  assert {
    condition     = length(module.services) == 5
    error_message = "Expected 5 ECS services regardless of NAT toggle."
  }
}
