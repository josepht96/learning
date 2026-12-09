# Plan-only tests for modules/ec2-instance. No real AWS credentials or cost required.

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
  name      = "batch-worker"
  vpc_id    = "vpc-0123456789abcdef0"
  subnet_id = "subnet-00000000000000001"
  ami_id    = "ami-0123456789abcdef0"
}

# ---------------------------------------------------------------------------
# Defaults: instance created, default SSM-managed IAM role, encrypted root vol.
# ---------------------------------------------------------------------------
run "defaults_create_instance" {
  command = plan

  assert {
    condition     = length(aws_instance.this) == 1
    error_message = "Expected 1 instance to be planned when create = true (default)."
  }

  assert {
    condition     = aws_instance.this[0].instance_type == "t3.micro"
    error_message = "Expected default instance_type of t3.micro."
  }

  assert {
    condition     = length(aws_iam_role.this) == 1
    error_message = "Expected a default IAM role to be created when iam_instance_profile_name is not supplied."
  }

  assert {
    condition     = aws_instance.this[0].root_block_device[0].encrypted == true
    error_message = "Expected root volume to be encrypted."
  }
}

# ---------------------------------------------------------------------------
# create = false -> zero resources of any kind.
# ---------------------------------------------------------------------------
run "create_false_creates_nothing" {
  command = plan

  variables {
    create = false
  }

  assert {
    condition     = length(aws_instance.this) == 0
    error_message = "Expected 0 instances when create = false."
  }

  assert {
    condition     = length(aws_security_group.this) == 0
    error_message = "Expected 0 security groups when create = false."
  }

  assert {
    condition     = length(aws_iam_role.this) == 0
    error_message = "Expected 0 IAM roles when create = false."
  }

  assert {
    condition     = length(aws_iam_instance_profile.this) == 0
    error_message = "Expected 0 IAM instance profiles when create = false."
  }
}

# ---------------------------------------------------------------------------
# Supplying an external instance profile should skip creating the default one.
# ---------------------------------------------------------------------------
run "external_instance_profile_skips_default_role" {
  command = plan

  variables {
    iam_instance_profile_name = "existing-profile"
  }

  assert {
    condition     = length(aws_iam_role.this) == 0
    error_message = "Expected no default IAM role when an external instance profile is supplied."
  }

  assert {
    condition     = aws_instance.this[0].iam_instance_profile == "existing-profile"
    error_message = "Expected instance to use the supplied external instance profile name."
  }
}

# ---------------------------------------------------------------------------
# Custom ingress rules should create matching ingress SG rules.
# ---------------------------------------------------------------------------
run "custom_ingress_rules" {
  command = plan

  variables {
    ingress_rules = [
      {
        description = "Allow custom app port"
        from_port   = 8443
        to_port     = 8443
        protocol    = "tcp"
        cidr_blocks = ["10.0.0.0/8"]
      }
    ]
  }

  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.custom) == 1
    error_message = "Expected 1 custom ingress rule to be planned."
  }
}
