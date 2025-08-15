locals {
  common_tags = merge(
    var.tags,
    {
      Module      = "terraform-aws-eks-instance"
      ManagedBy   = "Terraform"
      Environment = var.environment
    }
  )
}

################################################################################
# KMS Key for EKS Cluster Encryption
################################################################################

resource "aws_kms_key" "eks" {
  count = var.create_cluster && var.cluster_encryption_config_enabled ? 1 : 0

  description             = "EKS Secret Encryption Key for ${var.cluster_name}"
  deletion_window_in_days = var.cluster_encryption_config_kms_key_deletion_window_in_days
  enable_key_rotation     = var.cluster_encryption_config_kms_key_enable_key_rotation

  tags = merge(
    local.common_tags,
    {
      Name = "${var.cluster_name}-eks-encryption-key"
    }
  )
}

resource "aws_kms_alias" "eks" {
  count = var.create_cluster && var.cluster_encryption_config_enabled ? 1 : 0

  name          = "alias/${var.cluster_name}-eks-encryption-key"
  target_key_id = aws_kms_key.eks[0].key_id
}

################################################################################
# EKS Cluster
################################################################################

resource "aws_eks_cluster" "this" {
  count = var.create_cluster ? 1 : 0

  name     = var.cluster_name
  version  = var.cluster_version
  role_arn = aws_iam_role.cluster[0].arn

  vpc_config {
    subnet_ids              = var.subnet_ids
    endpoint_private_access = var.cluster_endpoint_private_access
    endpoint_public_access  = var.cluster_endpoint_public_access
    public_access_cidrs     = var.cluster_endpoint_public_access_cidrs
    security_group_ids      = var.cluster_additional_security_group_ids
  }

  dynamic "encryption_config" {
    for_each = var.cluster_encryption_config_enabled ? [1] : []

    content {
      provider {
        key_arn = var.cluster_encryption_config_kms_key_id != null ? var.cluster_encryption_config_kms_key_id : aws_kms_key.eks[0].arn
      }
      resources = var.cluster_encryption_config_resources
    }
  }

  dynamic "kubernetes_network_config" {
    for_each = var.cluster_ip_family != null || var.cluster_service_ipv4_cidr != null ? [1] : []

    content {
      ip_family         = var.cluster_ip_family
      service_ipv4_cidr = var.cluster_service_ipv4_cidr
    }
  }

  enabled_cluster_log_types = var.cluster_enabled_log_types

  depends_on = [
    aws_iam_role_policy_attachment.cluster_AmazonEKSClusterPolicy,
    aws_iam_role_policy_attachment.cluster_AmazonEKSVPCResourceController,
    aws_cloudwatch_log_group.this
  ]

  tags = merge(
    local.common_tags,
    {
      Name = var.cluster_name
    }
  )
}

################################################################################
# CloudWatch Log Group
################################################################################

resource "aws_cloudwatch_log_group" "this" {
  count = var.create_cluster && length(var.cluster_enabled_log_types) > 0 ? 1 : 0

  name              = "/aws/eks/${var.cluster_name}/cluster"
  retention_in_days = var.cloudwatch_log_group_retention_in_days
  kms_key_id        = var.cloudwatch_log_group_kms_key_id

  tags = local.common_tags
}

################################################################################
# EKS Cluster IAM Role
################################################################################

data "aws_iam_policy_document" "cluster_assume_role_policy" {
  count = var.create_cluster ? 1 : 0

  statement {
    sid     = "EKSClusterAssumeRole"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "cluster" {
  count = var.create_cluster ? 1 : 0

  name                  = "${var.cluster_name}-cluster-role"
  assume_role_policy    = data.aws_iam_policy_document.cluster_assume_role_policy[0].json
  force_detach_policies = true

  tags = merge(
    local.common_tags,
    {
      Name = "${var.cluster_name}-cluster-role"
    }
  )
}

resource "aws_iam_role_policy_attachment" "cluster_AmazonEKSClusterPolicy" {
  count = var.create_cluster ? 1 : 0

  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.cluster[0].name
}

resource "aws_iam_role_policy_attachment" "cluster_AmazonEKSVPCResourceController" {
  count = var.create_cluster ? 1 : 0

  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSVPCResourceController"
  role       = aws_iam_role.cluster[0].name
}

################################################################################
# EKS Node Group
################################################################################

resource "aws_eks_node_group" "this" {
  count = var.create_cluster && var.create_node_group ? 1 : 0

  cluster_name    = aws_eks_cluster.this[0].name
  node_group_name = var.node_group_name
  node_role_arn   = aws_iam_role.node_group[0].arn
  subnet_ids      = var.node_group_subnet_ids

  ami_type        = var.node_group_ami_type
  capacity_type   = var.node_group_capacity_type
  disk_size       = var.node_group_disk_size
  instance_types  = var.node_group_instance_types
  version         = var.node_group_version

  scaling_config {
    desired_size = var.node_group_desired_size
    max_size     = var.node_group_max_size
    min_size     = var.node_group_min_size
  }

  update_config {
    max_unavailable_percentage = var.node_group_max_unavailable_percentage
  }

  dynamic "remote_access" {
    for_each = var.node_group_key_name != null ? [1] : []

    content {
      ec2_ssh_key               = var.node_group_key_name
      source_security_group_ids = var.node_group_source_security_group_ids
    }
  }

  dynamic "launch_template" {
    for_each = var.node_group_use_launch_template ? [1] : []

    content {
      id      = aws_launch_template.node_group[0].id
      version = aws_launch_template.node_group[0].latest_version
    }
  }

  labels = var.node_group_labels

  dynamic "taint" {
    for_each = var.node_group_taints
    content {
      key    = taint.value.key
      value  = taint.value.value
      effect = taint.value.effect
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.node_group_AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.node_group_AmazonEKS_CNI_Policy,
    aws_iam_role_policy_attachment.node_group_AmazonEC2ContainerRegistryReadOnly,
  ]

  tags = merge(
    local.common_tags,
    {
      Name = var.node_group_name
    }
  )

  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }
}

################################################################################
# Launch Template (Optional)
################################################################################

resource "aws_launch_template" "node_group" {
  count = var.create_cluster && var.create_node_group && var.node_group_use_launch_template ? 1 : 0

  name_prefix = "${var.node_group_name}-"

  vpc_security_group_ids = var.node_group_launch_template_security_group_ids

  user_data = var.node_group_launch_template_user_data

  dynamic "block_device_mappings" {
    for_each = var.node_group_launch_template_block_device_mappings

    content {
      device_name = block_device_mappings.value.device_name

      ebs {
        volume_size           = lookup(block_device_mappings.value, "volume_size", 20)
        volume_type           = lookup(block_device_mappings.value, "volume_type", "gp3")
        iops                  = lookup(block_device_mappings.value, "iops", null)
        throughput            = lookup(block_device_mappings.value, "throughput", null)
        encrypted             = lookup(block_device_mappings.value, "encrypted", true)
        kms_key_id            = lookup(block_device_mappings.value, "kms_key_id", null)
        delete_on_termination = lookup(block_device_mappings.value, "delete_on_termination", true)
      }
    }
  }

  monitoring {
    enabled = var.node_group_enable_monitoring
  }

  tag_specifications {
    resource_type = "instance"
    tags = merge(
      local.common_tags,
      {
        Name = "${var.node_group_name}-node"
      }
    )
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${var.node_group_name}-launch-template"
    }
  )

  lifecycle {
    create_before_destroy = true
  }
}

################################################################################
# EKS Node Group IAM Role
################################################################################

data "aws_iam_policy_document" "node_group_assume_role_policy" {
  count = var.create_cluster && var.create_node_group ? 1 : 0

  statement {
    sid     = "EKSNodeGroupAssumeRole"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "node_group" {
  count = var.create_cluster && var.create_node_group ? 1 : 0

  name                  = "${var.node_group_name}-node-group-role"
  assume_role_policy    = data.aws_iam_policy_document.node_group_assume_role_policy[0].json
  force_detach_policies = true

  tags = merge(
    local.common_tags,
    {
      Name = "${var.node_group_name}-node-group-role"
    }
  )
}

resource "aws_iam_role_policy_attachment" "node_group_AmazonEKSWorkerNodePolicy" {
  count = var.create_cluster && var.create_node_group ? 1 : 0

  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.node_group[0].name
}

resource "aws_iam_role_policy_attachment" "node_group_AmazonEKS_CNI_Policy" {
  count = var.create_cluster && var.create_node_group ? 1 : 0

  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.node_group[0].name
}

resource "aws_iam_role_policy_attachment" "node_group_AmazonEC2ContainerRegistryReadOnly" {
  count = var.create_cluster && var.create_node_group ? 1 : 0

  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.node_group[0].name
}

# Additional IAM policies for node group
resource "aws_iam_role_policy_attachment" "node_group_additional" {
  count = var.create_cluster && var.create_node_group ? length(var.node_group_additional_policy_arns) : 0

  policy_arn = var.node_group_additional_policy_arns[count.index]
  role       = aws_iam_role.node_group[0].name
}
