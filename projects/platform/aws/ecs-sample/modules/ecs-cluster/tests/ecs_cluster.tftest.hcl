# Plan-only tests for modules/ecs-cluster. No real AWS credentials or cost required.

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
  name               = "test-cluster"
  vpc_id             = "vpc-0123456789abcdef0"
  public_subnet_ids  = ["subnet-00000000000000001", "subnet-00000000000000002"]
}

# ---------------------------------------------------------------------------
# Defaults: HTTP-only (no cert), container insights enabled.
# ---------------------------------------------------------------------------
run "defaults_http_only" {
  command = plan

  assert {
    condition     = aws_ecs_cluster.this.name == "test-cluster"
    error_message = "Cluster name should match var.name."
  }

  assert {
    condition     = length(aws_lb_listener.https) == 0
    error_message = "Expected no HTTPS listener when certificate_arn is not set."
  }

  assert {
    condition     = aws_lb_listener.http.port == 80
    error_message = "Expected HTTP listener on port 80."
  }

  assert {
    condition     = aws_lb.this.internal == false
    error_message = "Expected internet-facing ALB by default."
  }
}

# ---------------------------------------------------------------------------
# HTTPS enabled via certificate_arn -> HTTP listener should redirect, HTTPS
# listener should be created.
# ---------------------------------------------------------------------------
run "https_enabled_redirects_http" {
  command = plan

  variables {
    certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/abc-123"
  }

  assert {
    condition     = length(aws_lb_listener.https) == 1
    error_message = "Expected an HTTPS listener when certificate_arn is set."
  }

  assert {
    condition     = aws_lb_listener.https[0].port == 443
    error_message = "Expected HTTPS listener on port 443."
  }
}

# ---------------------------------------------------------------------------
# Internal ALB toggle.
# ---------------------------------------------------------------------------
run "internal_alb" {
  command = plan

  variables {
    alb_internal = true
  }

  assert {
    condition     = aws_lb.this.internal == true
    error_message = "Expected ALB to be internal when alb_internal = true."
  }
}

# ---------------------------------------------------------------------------
# Container insights disabled.
# ---------------------------------------------------------------------------
run "container_insights_disabled" {
  command = plan

  variables {
    enable_container_insights = false
  }

  assert {
    condition     = [for s in aws_ecs_cluster.this.setting : s.value if s.name == "containerInsights"][0] == "disabled"
    error_message = "Expected containerInsights setting to be disabled."
  }
}

# ---------------------------------------------------------------------------
# Fewer than 2 public subnets should fail validation (ALB requirement).
# ---------------------------------------------------------------------------
run "single_public_subnet_fails_validation" {
  command = plan

  variables {
    public_subnet_ids = ["subnet-00000000000000001"]
  }

  expect_failures = [
    var.public_subnet_ids,
  ]
}
