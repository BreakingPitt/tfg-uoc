variable "db_instance_class" {
  description = "Clase de instancia para RDS (PostgreSQL)."
  type        = string
  default     = "db.t3.medium"
}

variable "db_name" {
  description = "Nombre de la base de datos inicial."
  type        = string
  default     = "appdb"

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9_]{0,62}$", var.db_name))
    error_message = "db_name debe empezar por letra y contener solo letras, números o guion bajo (máx. 63 caracteres)."
  }
}

variable "db_username" {
  description = "Usuario master de la base de datos."
  type        = string
  default     = "dbadmin"

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9_]{0,15}$", var.db_username))
    error_message = "db_username debe empezar por letra y contener solo letras, números o guion bajo (máx. 16 caracteres)."
  }
}

variable "domain_name" {
  type        = string
  description = "Base domain for HIPAA demo infrastructure"
  default     = "hipaa-demo.internal"
}

variable "eks_node_instance_types" {
  description = "List of EC2 instance types for the EKS managed node group."
  type        = list(string)
  default     = ["t3.large"]
}

variable "eks_node_min_size" {
  description = "Minimum number of nodes in the EKS managed node group."
  type        = number
  default     = 1
}

variable "eks_node_max_size" {
  description = "Maximum number of nodes in the EKS managed node group."
  type        = number
  default     = 3
}

variable "eks_node_desired_size" {
  description = "Desired number of nodes in the EKS managed node group."
  type        = number
  default     = 2
}

variable "log_retention_days" {
  description = "Retención de logs en CloudWatch (días)."
  type        = number
  default     = 180
}

variable "opensearch_engine_version" {
  description = "OpenSearch engine version (e.g., OpenSearch_2.13)."
  type        = string
  default     = "OpenSearch_2.13"
}

variable "opensearch_instance_type" {
  description = "Instance type for OpenSearch data nodes."
  type        = string
  default     = "t3.small.search"
}

variable "opensearch_instance_count" {
  description = "Number of OpenSearch data nodes."
  type        = number
  default     = 2
}

variable "opensearch_az_count" {
  description = "Number of AZs for zone awareness (2 or 3)."
  type        = number
  default     = 2
}

variable "opensearch_ebs_volume_size" {
  description = "EBS volume size (GiB) for OpenSearch data nodes."
  type        = number
  default     = 50
}

variable "opensearch_dedicated_master_enabled" {
  description = "Enable dedicated master nodes."
  type        = bool
  default     = false
}

variable "opensearch_master_instance_type" {
  description = "Instance type for OpenSearch dedicated master nodes."
  type        = string
  default     = "t3.small.search"
}

variable "opensearch_master_instance_count" {
  description = "Number of dedicated master nodes (typically 3 when enabled)."
  type        = number
  default     = 3
}

variable "opensearch_master_username" {
  description = "Master username for OpenSearch fine-grained access control."
  type        = string
  default     = "masteradmin"
}
