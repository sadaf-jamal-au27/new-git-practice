module "apis" {
  source = "../../modules/apis"

  project_id = var.project_id
  services   = var.services
}

output "enabled_services" {
  value = module.apis.enabled_services
}
