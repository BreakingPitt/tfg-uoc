db_instance_class = "db.t3.medium"

db_name     = "appdb"
db_username = "dbadmin"

domain_name = "hipaa-demo.internal"

eks_node_instance_types = ["t3.large"]
eks_node_min_size       = 1
eks_node_max_size       = 3
eks_node_desired_size   = 2

log_retention_days = 180

opensearch_engine_version            = "OpenSearch_2.13"
opensearch_instance_type             = "t3.small.search"
opensearch_instance_count            = 2
opensearch_az_count                  = 2
opensearch_ebs_volume_size           = 50
opensearch_dedicated_master_enabled  = false
opensearch_master_instance_type      = "t3.small.search"
opensearch_master_instance_count     = 3
opensearch_master_username           = "masteradmin"
