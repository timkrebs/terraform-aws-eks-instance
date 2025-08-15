################################################################################
# General
################################################################################

variable "create_cluster" {
  description = "Whether to create the EKS cluster"
  type        = bool
  default     = true
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "tags" {
  description = "A mapping of tags to assign to all resources"
  type        = map(string)
  default     = {}
}

################################################################################
# EKS Cluster
################################################################################

variable "cluster_version" {
  description = "Kubernetes version to use for the EKS cluster"
  type        = string
  default     = null
}

variable "subnet_ids" {
  description = "A list of subnet IDs where the EKS cluster will be deployed"
  type        = list(string)
}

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

variable "cluster_additional_security_group_ids" {
  description = "List of additional security group IDs to associate with the EKS cluster"
  type        = list(string)
  default     = []
}

variable "cluster_ip_family" {
  description = "The IP family used to assign Kubernetes pod and service addresses. Valid values are ipv4 (default) and ipv6"
  type        = string
  default     = null
}

variable "cluster_service_ipv4_cidr" {
  description = "The CIDR block to assign Kubernetes service IP addresses from"
  type        = string
  default     = null
}

variable "cluster_enabled_log_types" {
  description = "A list of the desired control plane logging to enable. For more information, see Amazon EKS Control Plane Logging documentation"
  type        = list(string)
  default     = ["audit", "api", "authenticator"]
}

################################################################################
# EKS Cluster Encryption
################################################################################

variable "cluster_encryption_config_enabled" {
  description = "Determines whether cluster encryption config is enabled"
  type        = bool
  default     = true
}

variable "cluster_encryption_config_kms_key_id" {
  description = "KMS Key ID to use for cluster encryption config"
  type        = string
  default     = null
}

variable "cluster_encryption_config_kms_key_enable_key_rotation" {
  description = "Specifies whether key rotation is enabled for cluster encryption config KMS key"
  type        = bool
  default     = true
}

variable "cluster_encryption_config_kms_key_deletion_window_in_days" {
  description = "The waiting period, specified in number of days, after which the KMS key is deleted after destruction of the resource"
  type        = number
  default     = 30
}

variable "cluster_encryption_config_resources" {
  description = "List of strings with resources to be encrypted. Valid values: secrets"
  type        = list(string)
  default     = ["secrets"]
}

################################################################################
# CloudWatch Log Group
################################################################################

variable "cloudwatch_log_group_retention_in_days" {
  description = "Number of days to retain log events. Default retention - 90 days"
  type        = number
  default     = 90
}

variable "cloudwatch_log_group_kms_key_id" {
  description = "If a KMS Key ARN is set, this key will be used to encrypt the corresponding log group"
  type        = string
  default     = null
}

################################################################################
# EKS Node Group
################################################################################

variable "create_node_group" {
  description = "Whether to create the EKS node group"
  type        = bool
  default     = true
}

variable "node_group_name" {
  description = "Name of the EKS node group"
  type        = string
  default     = null
}

variable "node_group_subnet_ids" {
  description = "Identifiers of EC2 Subnets to associate with the EKS Node Group. If not specified, uses the same subnets as the cluster"
  type        = list(string)
  default     = null
}

variable "node_group_desired_size" {
  description = "Desired number of instances/nodes"
  type        = number
  default     = 3
}

variable "node_group_max_size" {
  description = "Maximum number of instances/nodes"
  type        = number
  default     = 6
}

variable "node_group_min_size" {
  description = "Minimum number of instances/nodes"
  type        = number
  default     = 1
}

variable "node_group_max_unavailable_percentage" {
  description = "Desired max percentage of unavailable worker nodes during node group update"
  type        = number
  default     = 25
}

variable "node_group_ami_type" {
  description = "Type of Amazon Machine Image (AMI) associated with the EKS Node Group"
  type        = string
  default     = "AL2_x86_64"
}

variable "node_group_capacity_type" {
  description = "Type of capacity associated with the EKS Node Group. Valid values: ON_DEMAND, SPOT"
  type        = string
  default     = "ON_DEMAND"
}

variable "node_group_disk_size" {
  description = "Disk size in GiB for worker nodes"
  type        = number
  default     = 50
}

variable "node_group_instance_types" {
  description = "List of instance types associated with the EKS Node Group"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_group_version" {
  description = "Kubernetes version. Defaults to EKS Cluster Kubernetes version"
  type        = string
  default     = null
}

variable "node_group_key_name" {
  description = "EC2 Key Pair name that provides access for remote communication with the worker nodes"
  type        = string
  default     = null
}

variable "node_group_source_security_group_ids" {
  description = "Set of EC2 Security Group IDs to allow SSH access (port 22) from on the worker nodes"
  type        = list(string)
  default     = []
}

variable "node_group_labels" {
  description = "Key-value map of Kubernetes labels. Only labels that are applied with the EKS API are managed by this argument"
  type        = map(string)
  default     = {}
}

variable "node_group_taints" {
  description = "The Kubernetes taints to be applied to the nodes in the node group"
  type = list(object({
    key    = string
    value  = string
    effect = string
  }))
  default = []
}

variable "node_group_additional_policy_arns" {
  description = "Additional policy ARNs to attach to the node group role"
  type        = list(string)
  default     = []
}

################################################################################
# Launch Template
################################################################################

variable "node_group_use_launch_template" {
  description = "Whether to use a launch template for the node group"
  type        = bool
  default     = false
}

variable "node_group_launch_template_security_group_ids" {
  description = "A list of security group IDs to associate with the launch template"
  type        = list(string)
  default     = []
}

variable "node_group_launch_template_user_data" {
  description = "The base64-encoded user data to provide when launching the instance"
  type        = string
  default     = null
}

variable "node_group_launch_template_block_device_mappings" {
  description = "Specify volumes to attach to the instance besides the volumes specified by the AMI"
  type        = list(any)
  default     = []
}

variable "node_group_enable_monitoring" {
  description = "Enables/disables detailed monitoring"
  type        = bool
  default     = true
}
