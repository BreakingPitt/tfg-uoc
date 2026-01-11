db_instance_class = "db.m6g.xlarge"

db_name     = "appdb"
db_username = "dbadmin"

domain_name = "hipaa-demo.internal"

eks_node_instance_types = ["m6i.xlarge"]
eks_node_min_size       = 3
eks_node_max_size       = 10
eks_node_desired_size   = 5

log_retention_days = 730  # 2 años, más alineado con auditoría HIPAA estricta

opensearch_engine_version            = "OpenSearch_2.13"
opensearch_instance_type             = "m6g.xlarge.search"
opensearch_instance_count            = 5
opensearch_az_count                  = 3
opensearch_ebs_volume_size           = 500
opensearch_dedicated_master_enabled  = true
opensearch_master_instance_type      = "m6g.large.search"
opensearch_master_instance_count     = 3
opensearch_master_username           = "masteradmin"
