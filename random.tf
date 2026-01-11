resource "random_password" "opensearch_master" {
  length  = 32
  special = true
}