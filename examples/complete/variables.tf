variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "complete-eks-cluster"
}

variable "cluster_version" {
  description = "Kubernetes version to use for the EKS cluster"
  type        = string
  default     = "1.28"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "prod"
}

variable "vpc_id" {
  description = "ID of the VPC where to create cluster"
  type        = string
}

# Cluster endpoint configuration
variable "cluster_endpoint_private_access" {
  description = "Indicates whether or not the Amazon EKS private API server endpoint is enabled"
  type        = bool
  default     = true
}

variable "cluster_endpoint_public_access" {
  description = "Indicates whether or not the Amazon EKS public API server endpoint is enabled"
  type        = bool
  default     = false
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "List of CIDR blocks which can access the Amazon EKS public API server endpoint"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

# CloudWatch configuration
variable "cloudwatch_log_group_retention_in_days" {
  description = "Number of days to retain log events"
  type        = number
  default     = 30
}

# Node group configuration
variable "node_group_name" {
  description = "Name of the EKS node group"
  type        = string
  default     = "complete-node-group"
}

variable "node_count" {
  description = "Number of worker nodes in the node group"
  type        = number
  default     = 3
}

variable "instance_types" {
  description = "List of instance types for the node group"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "capacity_type" {
  description = "Type of capacity associated with the EKS Node Group. Valid values: ON_DEMAND, SPOT"
  type        = string
  default     = "ON_DEMAND"
}

variable "disk_size" {
  description = "Disk size in GiB for worker nodes"
  type        = number
  default     = 50
}

variable "ami_type" {
  description = "Type of Amazon Machine Image (AMI) associated with the EKS Node Group"
  type        = string
  default     = "AL2_x86_64"
}

# Remote access configuration
variable "key_name" {
  description = "EC2 Key Pair name that provides access for remote communication with the worker nodes"
  type        = string
  default     = null
}

variable "ssh_access_cidrs" {
  description = "List of CIDR blocks that can access the worker nodes via SSH"
  type        = list(string)
  default     = ["10.0.0.0/8"]
}

# Launch template configuration
variable "use_launch_template" {
  description = "Whether to use a launch template for the node group"
  type        = bool
  default     = true
}

variable "enable_monitoring" {
  description = "Enables/disables detailed monitoring"
  type        = bool
  default     = true
}

variable "block_device_mappings" {
  description = "Specify volumes to attach to the instance besides the volumes specified by the AMI"
  type        = list(any)
  default = [
    {
      device_name = "/dev/xvda"
      volume_size = 50
      volume_type = "gp3"
      iops        = 3000
      throughput  = 125
      encrypted   = true
    }
  ]
}

# Node labels and taints
variable "node_labels" {
  description = "Key-value map of Kubernetes labels"
  type        = map(string)
  default = {
    "node.kubernetes.io/instance-type" = "worker"
    "environment"                      = "production"
  }
}

variable "node_taints" {
  description = "The Kubernetes taints to be applied to the nodes in the node group"
  type = list(object({
    key    = string
    value  = string
    effect = string
  }))
  default = []
}

# Additional IAM policies
variable "additional_policy_arns" {
  description = "Additional policy ARNs to attach to the node group role"
  type        = list(string)
  default = [
    "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy",
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  ]
}

variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default = {
    Environment = "prod"
    Project     = "complete-eks"
    Terraform   = "true"
  }
}
