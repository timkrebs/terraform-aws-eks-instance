################################################################################
# Cluster
################################################################################

output "cluster_arn" {
  description = "The Amazon Resource Name (ARN) of the cluster"
  value       = try(aws_eks_cluster.this[0].arn, null)
}

output "cluster_id" {
  description = "The ID of the EKS cluster. Note: currently a value is returned only for local EKS clusters created on Outposts"
  value       = try(aws_eks_cluster.this[0].cluster_id, null)
}

output "cluster_name" {
  description = "The name of the cluster"
  value       = try(aws_eks_cluster.this[0].name, null)
}

output "cluster_endpoint" {
  description = "Endpoint for your Kubernetes API server"
  value       = try(aws_eks_cluster.this[0].endpoint, null)
}

output "cluster_version" {
  description = "The Kubernetes version for the cluster"
  value       = try(aws_eks_cluster.this[0].version, null)
}

output "cluster_platform_version" {
  description = "Platform version for the cluster"
  value       = try(aws_eks_cluster.this[0].platform_version, null)
}

output "cluster_status" {
  description = "Status of the EKS cluster. One of `CREATING`, `ACTIVE`, `DELETING`, `FAILED`"
  value       = try(aws_eks_cluster.this[0].status, null)
}

output "cluster_primary_security_group_id" {
  description = "Cluster security group that was created by Amazon EKS for the cluster. Managed node groups use this security group for control-plane-to-data-plane communication. Referred to as 'Cluster security group' in the EKS console"
  value       = try(aws_eks_cluster.this[0].vpc_config[0].cluster_security_group_id, null)
}

output "cluster_certificate_authority_data" {
  description = "Base64 encoded certificate data required to communicate with the cluster"
  value       = try(aws_eks_cluster.this[0].certificate_authority[0].data, null)
}

output "cluster_tls_certificate_sha1_fingerprint" {
  description = "The SHA1 fingerprint of the public key of the cluster's certificate"
  value       = try(aws_eks_cluster.this[0].identity[0].oidc[0].issuer, null)
}

output "cluster_oidc_issuer_url" {
  description = "The URL on the EKS cluster for the OpenID Connect identity provider"
  value       = try(aws_eks_cluster.this[0].identity[0].oidc[0].issuer, null)
}

################################################################################
# CloudWatch Log Group
################################################################################

output "cloudwatch_log_group_name" {
  description = "Name of cloudwatch log group created"
  value       = try(aws_cloudwatch_log_group.this[0].name, null)
}

output "cloudwatch_log_group_arn" {
  description = "Arn of cloudwatch log group created"
  value       = try(aws_cloudwatch_log_group.this[0].arn, null)
}

################################################################################
# EKS Cluster IAM Role
################################################################################

output "cluster_iam_role_name" {
  description = "IAM role name associated with EKS cluster"
  value       = try(aws_iam_role.cluster[0].name, null)
}

output "cluster_iam_role_arn" {
  description = "IAM role ARN associated with EKS cluster"
  value       = try(aws_iam_role.cluster[0].arn, null)
}

output "cluster_iam_role_unique_id" {
  description = "Stable and unique string identifying the IAM role"
  value       = try(aws_iam_role.cluster[0].unique_id, null)
}

################################################################################
# EKS Node Group
################################################################################

output "node_group_arn" {
  description = "Amazon Resource Name (ARN) of the EKS Node Group"
  value       = try(aws_eks_node_group.this[0].arn, null)
}

output "node_group_id" {
  description = "EKS cluster name and EKS node group name separated by a colon (:)"
  value       = try(aws_eks_node_group.this[0].id, null)
}

output "node_group_status" {
  description = "Status of the EKS Node Group"
  value       = try(aws_eks_node_group.this[0].status, null)
}

output "node_group_capacity_type" {
  description = "Type of capacity associated with the EKS Node Group. Valid values: `ON_DEMAND`, `SPOT`"
  value       = try(aws_eks_node_group.this[0].capacity_type, null)
}

output "node_group_instance_types" {
  description = "List of instance types associated with EKS Node Group"
  value       = try(aws_eks_node_group.this[0].instance_types, null)
}

output "node_group_ami_type" {
  description = "Type of Amazon Machine Image (AMI) associated with the EKS Node Group. Defaults to `AL2_x86_64`. Valid values: `AL2_x86_64`, `AL2_x86_64_GPU`, `AL2_ARM_64`"
  value       = try(aws_eks_node_group.this[0].ami_type, null)
}

output "node_group_disk_size" {
  description = "Disk size in GiB for worker nodes. Defaults to `20`. Terraform will only perform drift detection if a configuration value is provided"
  value       = try(aws_eks_node_group.this[0].disk_size, null)
}

output "node_group_version" {
  description = "Kubernetes version. Defaults to EKS Cluster Kubernetes version. Terraform will only perform drift detection if a configuration value is provided"
  value       = try(aws_eks_node_group.this[0].version, null)
}

output "node_group_resources" {
  description = "List of objects containing information about underlying resources"
  value       = try(aws_eks_node_group.this[0].resources, null)
}

output "node_group_scaling_config" {
  description = "Configuration block with scaling settings"
  value       = try(aws_eks_node_group.this[0].scaling_config, null)
}

output "node_group_remote_access" {
  description = "Configuration block with remote access settings"
  value       = try(aws_eks_node_group.this[0].remote_access, null)
}

output "node_group_labels" {
  description = "Key-value map of Kubernetes labels. Only labels that are applied with the EKS API are managed by this argument"
  value       = try(aws_eks_node_group.this[0].labels, null)
}

output "node_group_taints" {
  description = "The Kubernetes taints to be applied to the nodes in the node group"
  value       = try(aws_eks_node_group.this[0].taints, null)
}

################################################################################
# EKS Node Group IAM Role
################################################################################

output "node_group_iam_role_name" {
  description = "The name of the IAM role"
  value       = try(aws_iam_role.node_group[0].name, null)
}

output "node_group_iam_role_arn" {
  description = "The Amazon Resource Name (ARN) specifying the IAM role"
  value       = try(aws_iam_role.node_group[0].arn, null)
}

output "node_group_iam_role_unique_id" {
  description = "Stable and unique string identifying the IAM role"
  value       = try(aws_iam_role.node_group[0].unique_id, null)
}

################################################################################
# Launch Template
################################################################################

output "launch_template_id" {
  description = "The ID of the launch template"
  value       = try(aws_launch_template.node_group[0].id, null)
}

output "launch_template_arn" {
  description = "The ARN of the launch template"
  value       = try(aws_launch_template.node_group[0].arn, null)
}

output "launch_template_name" {
  description = "The name of the launch template"
  value       = try(aws_launch_template.node_group[0].name, null)
}

output "launch_template_latest_version" {
  description = "The latest version of the launch template"
  value       = try(aws_launch_template.node_group[0].latest_version, null)
}

output "launch_template_default_version" {
  description = "The default version of the launch template"
  value       = try(aws_launch_template.node_group[0].default_version, null)
}

################################################################################
# KMS
################################################################################

output "kms_key_arn" {
  description = "The Amazon Resource Name (ARN) of the key"
  value       = try(aws_kms_key.eks[0].arn, null)
}

output "kms_key_id" {
  description = "The globally unique identifier for the key"
  value       = try(aws_kms_key.eks[0].key_id, null)
}

output "kms_key_policy" {
  description = "The IAM resource policy for the key"
  value       = try(aws_kms_key.eks[0].policy, null)
}
