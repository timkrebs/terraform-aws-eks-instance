################################################################################
# Cluster
################################################################################

output "cluster_arn" {
  description = "The Amazon Resource Name (ARN) of the cluster"
  value       = module.eks.cluster_arn
}

output "cluster_name" {
  description = "The name of the cluster"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "Endpoint for your Kubernetes API server"
  value       = module.eks.cluster_endpoint
}

output "cluster_version" {
  description = "The Kubernetes version for the cluster"
  value       = module.eks.cluster_version
}

output "cluster_platform_version" {
  description = "Platform version for the cluster"
  value       = module.eks.cluster_platform_version
}

output "cluster_status" {
  description = "Status of the EKS cluster"
  value       = module.eks.cluster_status
}

output "cluster_primary_security_group_id" {
  description = "Cluster security group that was created by Amazon EKS for the cluster"
  value       = module.eks.cluster_primary_security_group_id
}

output "cluster_certificate_authority_data" {
  description = "Base64 encoded certificate data required to communicate with the cluster"
  value       = module.eks.cluster_certificate_authority_data
  sensitive   = true
}

output "cluster_oidc_issuer_url" {
  description = "The URL on the EKS cluster for the OpenID Connect identity provider"
  value       = module.eks.cluster_oidc_issuer_url
}

################################################################################
# CloudWatch Log Group
################################################################################

output "cloudwatch_log_group_name" {
  description = "Name of cloudwatch log group created"
  value       = module.eks.cloudwatch_log_group_name
}

output "cloudwatch_log_group_arn" {
  description = "Arn of cloudwatch log group created"
  value       = module.eks.cloudwatch_log_group_arn
}

################################################################################
# EKS Cluster IAM Role
################################################################################

output "cluster_iam_role_name" {
  description = "IAM role name associated with EKS cluster"
  value       = module.eks.cluster_iam_role_name
}

output "cluster_iam_role_arn" {
  description = "IAM role ARN associated with EKS cluster"
  value       = module.eks.cluster_iam_role_arn
}

################################################################################
# EKS Node Group
################################################################################

output "node_group_arn" {
  description = "Amazon Resource Name (ARN) of the EKS Node Group"
  value       = module.eks.node_group_arn
}

output "node_group_id" {
  description = "EKS cluster name and EKS node group name separated by a colon"
  value       = module.eks.node_group_id
}

output "node_group_status" {
  description = "Status of the EKS Node Group"
  value       = module.eks.node_group_status
}

output "node_group_capacity_type" {
  description = "Type of capacity associated with the EKS Node Group"
  value       = module.eks.node_group_capacity_type
}

output "node_group_instance_types" {
  description = "List of instance types associated with EKS Node Group"
  value       = module.eks.node_group_instance_types
}

output "node_group_scaling_config" {
  description = "Configuration block with scaling settings"
  value       = module.eks.node_group_scaling_config
}

################################################################################
# EKS Node Group IAM Role
################################################################################

output "node_group_iam_role_name" {
  description = "The name of the IAM role"
  value       = module.eks.node_group_iam_role_name
}

output "node_group_iam_role_arn" {
  description = "The Amazon Resource Name (ARN) specifying the IAM role"
  value       = module.eks.node_group_iam_role_arn
}

################################################################################
# Launch Template
################################################################################

output "launch_template_id" {
  description = "The ID of the launch template"
  value       = module.eks.launch_template_id
}

output "launch_template_arn" {
  description = "The ARN of the launch template"
  value       = module.eks.launch_template_arn
}

output "launch_template_latest_version" {
  description = "The latest version of the launch template"
  value       = module.eks.launch_template_latest_version
}

################################################################################
# KMS
################################################################################

output "cluster_kms_key_arn" {
  description = "The Amazon Resource Name (ARN) of the cluster KMS key"
  value       = aws_kms_key.cluster_encryption.arn
}

output "cluster_kms_key_id" {
  description = "The globally unique identifier for the cluster KMS key"
  value       = aws_kms_key.cluster_encryption.key_id
}

################################################################################
# Security Groups
################################################################################

output "node_group_additional_security_group_id" {
  description = "ID of the additional security group for node group"
  value       = aws_security_group.node_group_additional.id
}
