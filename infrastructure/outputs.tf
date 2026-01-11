output "aws_account_id" {
  description = "AWS account ID where the infrastructure is deployed."
  value       = data.aws_caller_identity.current.account_id
}

output "aws_region" {
  description = "AWS region selected for the deployment."
  value       = data.aws_region.current.region
}

output "vpc_id" {
  description = "VPC ID."
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "Primary VPC CIDR block."
  value       = module.vpc.vpc_cidr_block
}

output "subnet_public_ids" {
  description = "Public subnet IDs."
  value       = module.vpc.public_subnets
}

output "subnet_private_ids" {
  description = "Private subnet IDs."
  value       = module.vpc.private_subnets
}

output "subnet_database_ids" {
  description = "Database subnet IDs (RDS subnets)."
  value       = module.vpc.database_subnets
}

output "vpc_endpoint_ids" {
  description = "Created VPC Endpoint IDs (Gateway/Interface)."
  value       = module.vpc_endpoints.endpoints
}

output "sg_eks_node_id" {
  description = "EKS node security group ID (authorized source towards RDS)."
  value       = module.eks.node_security_group_id
}

output "sg_rds_id" {
  description = "RDS security group ID (allows PostgreSQL only from EKS)."
  value       = module.sg_rds.security_group_id
}

output "kms_rds_key_arn" {
  description = "ARN of the KMS key used for RDS encryption."
  value       = module.kms_rds.key_arn
}

output "kms_ecr_key_arn" {
  description = "ARN of the KMS key used for ECR encryption."
  value       = module.kms_ecr.key_arn
}

output "kms_eks_key_arn" {
  description = "ARN of the KMS key used to encrypt EKS secrets/logs."
  value       = module.kms_eks.key_arn
}

output "rds_identifier" {
  description = "RDS instance identifier."
  value       = module.rds.db_instance_identifier
}

output "rds_engine" {
  description = "Database engine."
  value       = module.rds.db_instance_engine
}

output "rds_endpoint" {
  description = "RDS connection endpoint (reachable only within the VPC)."
  value       = module.rds.db_instance_endpoint
}

output "rds_port" {
  description = "RDS port."
  value       = module.rds.db_instance_port
}

output "rds_secret_arn" {
  description = "ARN of the Secrets Manager secret containing the RDS managed master credentials."
  value       = try(module.rds.db_instance_master_user_secret_arn, null)
  sensitive   = true
}

output "ecr_repository_name" {
  description = "ECR repository name."
  value       = module.ecr.repository_name
}

output "ecr_repository_url" {
  description = "ECR repository URL."
  value       = module.ecr.repository_url
}

output "efs_id" {
  description = "EFS file system ID."
  value       = module.efs.id
}

output "efs_arn" {
  description = "EFS file system ARN."
  value       = module.efs.arn
}

output "efs_dns_name" {
  description = "EFS DNS name (used to mount from clients within the VPC)."
  value       = module.efs.dns_name
}

output "efs_security_group_id" {
  description = "Security group ID associated with the EFS mount targets (created by the module)."
  value       = module.efs.security_group_id
}

output "efs_access_points" {
  description = "EFS access points (map)."
  value       = module.efs.access_points
}

output "efs_access_point_app_id" {
  description = "Access point ID for 'app' (if present)."
  value       = try(module.efs.access_points["app"].id, null)
}
output "eks_cluster_name" {
  description = "EKS cluster name."
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "EKS API server endpoint."
  value       = module.eks.cluster_endpoint
}

output "eks_cluster_security_group_id" {
  description = "EKS cluster security group id."
  value       = module.eks.cluster_security_group_id
}

output "eks_node_security_group_id" {
  description = "EKS node security group id."
  value       = module.eks.node_security_group_id
}

output "eks_oidc_provider_arn" {
  description = "OIDC provider ARN for IRSA."
  value       = module.eks.oidc_provider_arn
}

output "opensearch_domain_arn" {
  description = "The Amazon Resource Name (ARN) of the OpenSearch domain."
  value       = module.opensearch.domain_arn
}

output "opensearch_domain_id" {
  description = "The unique identifier for the OpenSearch domain."
  value       = module.opensearch.domain_id
}

output "opensearch_domain_name" {
  description = "The name of the OpenSearch domain."
  value       = module.opensearch.domain_name
}

output "opensearch_domain_endpoint" {
  description = "Domain endpoint used for indexing/searching (inside the VPC)."
  value       = module.opensearch.domain_endpoint
}

output "opensearch_dashboard_endpoint" {
  description = "OpenSearch Dashboards endpoint (no scheme). Prefix with https://"
  value       = module.opensearch.domain_dashboard_endpoint
}

output "opensearch_security_group_id" {
  description = "Security Group ID attached to the OpenSearch domain."
  value       = module.opensearch.security_group_id
}

output "opensearch_cloudwatch_logs" {
  description = "Map of CloudWatch log groups created for OpenSearch."
  value       = module.opensearch.cloudwatch_logs
}

output "opensearch_master_secret_arn" {
  description = "ARN of the Secrets Manager secret storing OpenSearch master credentials."
  value       = module.opensearch_master_secret.secret_arn
}

