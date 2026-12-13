module "compute_engine" {
  source = "../../modules/compute_engine"

  project_id            = var.project_id
  name                  = var.name
  region                = var.region
  zone                  = var.zone
  machine_type          = var.machine_type
  network_name          = var.network_name
  subnet_name           = var.subnet_name
  boot_disk_image       = var.boot_disk_image
  boot_disk_size_gb     = var.boot_disk_size_gb
  tags                  = var.tags
  labels                = var.labels
  service_account_email = var.service_account_email
}

output "instance_name" {
  value = module.compute_engine.instance_name
}

output "instance_self_link" {
  value = module.compute_engine.instance_self_link
}

output "internal_ip" {
  value = module.compute_engine.internal_ip
}
