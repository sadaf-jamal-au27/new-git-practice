module "cloud_sql" {
  source = "../../modules/cloud_sql"

  project_id          = var.project_id
  name                = var.name
  region              = var.region
  database_version    = var.database_version
  tier                = var.tier
  disk_size_gb        = var.disk_size_gb
  availability_type   = var.availability_type
  deletion_protection = var.deletion_protection
  network_name        = var.network_name
  database_name       = var.database_name
}

output "instance_name" {
  value = module.cloud_sql.instance_name
}

output "private_ip_address" {
  value = module.cloud_sql.private_ip_address
}

output "database_name" {
  value = module.cloud_sql.database_name
}
