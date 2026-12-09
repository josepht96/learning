# Plan-only tests for modules/ecs-service. No real AWS credentials or cost required.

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
  service_name            = "order-service"
  cluster_id              = "arn:aws:ecs:us-east-1:123456789012:cluster/test-cluster"
  cluster_name            = "test-cluster"
  vpc_id                  = "vpc-0123456789abcdef0"
  private_subnet_ids      = ["subnet-00000000000000001", "subnet-00000000000000002"]
  alb_security_group_id   = "sg-0123456789abcdef0"
  listener_arn            = "arn:aws:elasticloadbalancing:us-east-1:123456789012:listener/app/test/abc/def"
  path_pattern             = "/orders/*"
  listener_rule_priority  = 10
}

# ---------------------------------------------------------------------------
# Defaults: autoscaling enabled, 1 desired task, Fargate.
# ---------------------------------------------------------------------------
run "defaults" {
  command = plan

  assert {
    condition     = contains(aws_ecs_task_definition.this.requires_compatibilities, "FARGATE")
    error_message = "Expected Fargate launch type."
  }

  assert {
    condition     = aws_ecs_service.this.desired_count == 1
    error_message = "Expected default desired_count of 1."
  }

  assert {
    condition     = length(aws_appautoscaling_target.this) == 1
    error_message = "Expected autoscaling target to be created by default."
  }

  assert {
    condition     = length(aws_appautoscaling_policy.cpu) == 1
    error_message = "Expected CPU autoscaling policy to be created by default."
  }

  assert {
    condition     = length(aws_appautoscaling_policy.memory) == 1
    error_message = "Expected memory autoscaling policy to be created by default."
  }

  assert {
    condition     = aws_lb_listener_rule.this.priority == 10
    error_message = "Expected listener rule priority to match var.listener_rule_priority."
  }

  assert {
    condition     = aws_ecr_repository.this.name == "order-service"
    error_message = "Expected ECR repo name to match service_name."
  }
}

# ---------------------------------------------------------------------------
# Autoscaling disabled -> no appautoscaling resources.
# ---------------------------------------------------------------------------
run "autoscaling_disabled" {
  command = plan

  variables {
    enable_autoscaling = false
  }

  assert {
    condition     = length(aws_appautoscaling_target.this) == 0
    error_message = "Expected no autoscaling target when enable_autoscaling = false."
  }

  assert {
    condition     = length(aws_appautoscaling_policy.cpu) == 0
    error_message = "Expected no CPU autoscaling policy when enable_autoscaling = false."
  }

  assert {
    condition     = length(aws_appautoscaling_policy.memory) == 0
    error_message = "Expected no memory autoscaling policy when enable_autoscaling = false."
  }
}

# ---------------------------------------------------------------------------
# Custom container port should propagate to task def, target group, and SG rule.
# ---------------------------------------------------------------------------
run "custom_container_port" {
  command = plan

  variables {
    container_port = 9090
  }

  assert {
    condition     = aws_lb_target_group.this.port == 9090
    error_message = "Expected target group port to match custom container_port."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.from_alb.from_port == 9090
    error_message = "Expected ingress rule port to match custom container_port."
  }
}

# ---------------------------------------------------------------------------
# Invalid service_name (uppercase/invalid chars) should fail validation.
# ---------------------------------------------------------------------------
run "invalid_service_name_fails_validation" {
  command = plan

  variables {
    service_name = "Order_Service"
  }

  expect_failures = [
    var.service_name,
  ]
}

# ---------------------------------------------------------------------------
# Listener rule priority out of range should fail validation.
# ---------------------------------------------------------------------------
run "invalid_priority_fails_validation" {
  command = plan

  variables {
    listener_rule_priority = 0
  }

  expect_failures = [
    var.listener_rule_priority,
  ]
}

# ---------------------------------------------------------------------------
# Negative desired_count should fail validation.
# ---------------------------------------------------------------------------
run "negative_desired_count_fails_validation" {
  command = plan

  variables {
    desired_count = -1
  }

  expect_failures = [
    var.desired_count,
  ]
}
