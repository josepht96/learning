# Plan-only tests for modules/vpc. No real AWS credentials or cost required.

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
  name = "test-vpc"
  azs  = ["us-east-1a", "us-east-1b"]
}

# ---------------------------------------------------------------------------
# Defaults: public + private subnets, IGW, single NAT gateway.
# ---------------------------------------------------------------------------
run "defaults_create_expected_topology" {
  command = plan

  assert {
    condition     = length(aws_subnet.public) == 2
    error_message = "Expected 2 public subnets with default public_subnet_cidrs."
  }

  assert {
    condition     = length(aws_subnet.private) == 2
    error_message = "Expected 2 private subnets with default private_subnet_cidrs."
  }

  assert {
    condition     = length(aws_internet_gateway.this) == 1
    error_message = "Expected an Internet Gateway to be created by default."
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 1
    error_message = "Expected exactly 1 NAT Gateway when single_nat_gateway = true (default)."
  }

  assert {
    condition     = length(aws_eip.nat) == 1
    error_message = "Expected exactly 1 NAT EIP to accompany the single NAT Gateway."
  }
}

# ---------------------------------------------------------------------------
# NAT Gateway disabled entirely.
# ---------------------------------------------------------------------------
run "nat_disabled_creates_no_nat_resources" {
  command = plan

  variables {
    create_nat_gateway = false
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 0
    error_message = "Expected 0 NAT Gateways when create_nat_gateway = false."
  }

  assert {
    condition     = length(aws_eip.nat) == 0
    error_message = "Expected 0 NAT EIPs when create_nat_gateway = false."
  }

  assert {
    condition     = length(aws_route.private_nat_access) == 0
    error_message = "Expected 0 private NAT routes when create_nat_gateway = false."
  }
}

# ---------------------------------------------------------------------------
# One NAT Gateway per AZ instead of a single shared one.
# ---------------------------------------------------------------------------
run "per_az_nat_gateway" {
  command = plan

  variables {
    single_nat_gateway = false
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 2
    error_message = "Expected 1 NAT Gateway per public subnet/AZ when single_nat_gateway = false."
  }
}

# ---------------------------------------------------------------------------
# Public subnets disabled -> IGW and NAT must not be created either, even if
# requested, since they depend on public subnets.
# ---------------------------------------------------------------------------
run "no_public_subnets_disables_igw_and_nat" {
  command = plan

  variables {
    create_public_subnets = false
  }

  assert {
    condition     = length(aws_subnet.public) == 0
    error_message = "Expected 0 public subnets when create_public_subnets = false."
  }

  assert {
    condition     = length(aws_internet_gateway.this) == 0
    error_message = "Expected IGW to be skipped when there are no public subnets to route through it."
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 0
    error_message = "Expected NAT Gateway to be skipped when there are no public subnets to host it."
  }
}

# ---------------------------------------------------------------------------
# Private subnets disabled -> no private route tables, no NAT needed.
# ---------------------------------------------------------------------------
run "no_private_subnets" {
  command = plan

  variables {
    create_private_subnets = false
  }

  assert {
    condition     = length(aws_subnet.private) == 0
    error_message = "Expected 0 private subnets when create_private_subnets = false."
  }

  assert {
    condition     = length(aws_route_table.private) == 0
    error_message = "Expected 0 private route tables when create_private_subnets = false."
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 0
    error_message = "Expected NAT Gateway to be skipped when there are no private subnets to serve."
  }
}

# ---------------------------------------------------------------------------
# Invalid CIDR should fail variable validation at plan time.
# ---------------------------------------------------------------------------
run "invalid_cidr_block_fails_validation" {
  command = plan

  variables {
    cidr_block = "not-a-cidr"
  }

  expect_failures = [
    var.cidr_block,
  ]
}

# ---------------------------------------------------------------------------
# Empty AZ list should fail variable validation.
# ---------------------------------------------------------------------------
run "empty_azs_fails_validation" {
  command = plan

  variables {
    azs = []
  }

  expect_failures = [
    var.azs,
  ]
}
