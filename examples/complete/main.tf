provider "aws" {
  region = var.region
}

# Data sources for existing VPC and subnets
data "aws_vpc" "main" {
  id = var.vpc_id
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.main.id]
  }

  tags = {
    Type = "private"
  }
}

data "aws_subnets" "public" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.main.id]
  }

  tags = {
    Type = "public"
  }
}

# KMS key for EKS cluster encryption
resource "aws_kms_key" "cluster_encryption" {
  description             = "EKS Cluster Encryption Key"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = merge(var.tags, {
    Name = "${var.cluster_name}-cluster-encryption-key"
  })
}

resource "aws_kms_alias" "cluster_encryption" {
  name          = "alias/${var.cluster_name}-cluster-encryption"
  target_key_id = aws_kms_key.cluster_encryption.key_id
}

# Security group for additional node group access
resource "aws_security_group" "node_group_additional" {
  name_prefix = "${var.cluster_name}-node-group-additional-"
  vpc_id      = data.aws_vpc.main.id

  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.ssh_access_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.cluster_name}-node-group-additional-sg"
  })
}

# Complete EKS cluster with all features
module "eks" {
  source = "../../"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version
  environment     = var.environment

  # Use private subnets for cluster
  subnet_ids = data.aws_subnets.private.ids

  # Cluster endpoint configuration
  cluster_endpoint_private_access                = var.cluster_endpoint_private_access
  cluster_endpoint_public_access                 = var.cluster_endpoint_public_access
  cluster_endpoint_public_access_cidrs           = var.cluster_endpoint_public_access_cidrs
  cluster_additional_security_group_ids          = [aws_security_group.node_group_additional.id]

  # Enable encryption with custom KMS key
  cluster_encryption_config_enabled              = true
  cluster_encryption_config_kms_key_id           = aws_kms_key.cluster_encryption.arn
  cluster_encryption_config_resources            = ["secrets"]

  # Enable all log types
  cluster_enabled_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]

  # CloudWatch configuration
  cloudwatch_log_group_retention_in_days = var.cloudwatch_log_group_retention_in_days

  # Node group configuration
  node_group_name                  = var.node_group_name
  node_group_subnet_ids            = data.aws_subnets.private.ids
  node_group_desired_size          = var.node_count
  node_group_max_size              = var.node_count + 5
  node_group_min_size              = 1
  node_group_max_unavailable_percentage = 25

  # Instance configuration
  node_group_instance_types = var.instance_types
  node_group_capacity_type  = var.capacity_type
  node_group_disk_size      = var.disk_size
  node_group_ami_type       = var.ami_type

  # Remote access configuration
  node_group_key_name = var.key_name
  node_group_source_security_group_ids = var.key_name != null ? [aws_security_group.node_group_additional.id] : []

  # Launch template configuration
  node_group_use_launch_template                    = var.use_launch_template
  node_group_launch_template_security_group_ids     = var.use_launch_template ? [aws_security_group.node_group_additional.id] : []
  node_group_launch_template_block_device_mappings  = var.use_launch_template ? var.block_device_mappings : []
  node_group_enable_monitoring                      = var.enable_monitoring

  # Labels and taints
  node_group_labels = var.node_labels
  node_group_taints = var.node_taints

  # Additional IAM policies
  node_group_additional_policy_arns = var.additional_policy_arns

  tags = var.tags
}
