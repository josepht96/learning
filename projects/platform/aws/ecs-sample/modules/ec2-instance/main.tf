locals {
  create = var.create

  default_user_data = <<-EOT
    #!/bin/bash
    set -euxo pipefail

    # Example bootstrap: install Docker and the SSM agent so this instance can
    # run containerized workloads and be managed without SSH.
    dnf -y update
    dnf -y install docker
    systemctl enable --now docker
    usermod -aG docker ec2-user || true

    systemctl enable --now amazon-ssm-agent || true
  EOT

  user_data = var.user_data != null ? var.user_data : local.default_user_data

  tags = merge(
    {
      Name = var.name
    },
    var.tags,
  )
}

# ---------------------------------------------------------------------------
# Security group
# ---------------------------------------------------------------------------

resource "aws_security_group" "this" {
  count = local.create ? 1 : 0

  name        = "${var.name}-instance"
  description = "Security group for ${var.name} EC2 instance"
  vpc_id      = var.vpc_id

  tags = merge(local.tags, {
    Name = "${var.name}-instance"
  })
}

resource "aws_vpc_security_group_ingress_rule" "custom" {
  for_each = local.create ? { for idx, rule in var.ingress_rules : idx => rule } : {}

  security_group_id = aws_security_group.this[0].id
  description       = each.value.description
  from_port         = each.value.from_port
  to_port           = each.value.to_port
  ip_protocol       = each.value.protocol
  cidr_ipv4         = each.value.cidr_blocks[0]
}

resource "aws_vpc_security_group_egress_rule" "all" {
  count = local.create ? 1 : 0

  security_group_id = aws_security_group.this[0].id
  description       = "Allow all egress"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# ---------------------------------------------------------------------------
# IAM instance profile (default: SSM-managed, no inbound SSH required)
# ---------------------------------------------------------------------------

data "aws_iam_policy_document" "ec2_assume_role" {
  count = local.create && var.iam_instance_profile_name == null ? 1 : 0

  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  count = local.create && var.iam_instance_profile_name == null ? 1 : 0

  name               = "${var.name}-instance"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role[0].json

  tags = local.tags
}

resource "aws_iam_role_policy_attachment" "ssm" {
  count = local.create && var.iam_instance_profile_name == null ? 1 : 0

  role       = aws_iam_role.this[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "this" {
  count = local.create && var.iam_instance_profile_name == null ? 1 : 0

  name = "${var.name}-instance"
  role = aws_iam_role.this[0].name

  tags = local.tags
}

locals {
  instance_profile_name = var.iam_instance_profile_name != null ? var.iam_instance_profile_name : (
    local.create ? aws_iam_instance_profile.this[0].name : null
  )
}

# ---------------------------------------------------------------------------
# EC2 instance
# ---------------------------------------------------------------------------

resource "aws_instance" "this" {
  count = local.create ? 1 : 0

  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.this[0].id]
  associate_public_ip_address = var.associate_public_ip
  key_name                    = var.key_name
  monitoring                  = var.enable_detailed_monitoring
  iam_instance_profile        = local.instance_profile_name
  user_data                   = local.user_data

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = var.root_volume_type
    encrypted   = true
  }

  lifecycle {
    precondition {
      condition     = var.ami_id != null
      error_message = "var.ami_id must be set when var.create = true."
    }
  }

  tags = local.tags
}
