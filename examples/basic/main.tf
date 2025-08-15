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

# Basic EKS cluster
module "eks" {
  source = "../../"

  cluster_name = var.cluster_name
  environment  = var.environment

  # Use private subnets for cluster
  subnet_ids = data.aws_subnets.private.ids

  # Use public subnets for node group
  node_group_subnet_ids = data.aws_subnets.public.ids

  # Node group configuration with variable size
  node_group_desired_size = var.node_count
  node_group_max_size     = var.node_count + 3
  node_group_min_size     = 1

  node_group_instance_types = var.instance_types

  tags = var.tags
}
