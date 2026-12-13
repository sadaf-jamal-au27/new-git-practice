module "vpc" {
  source = "../../modules/vpc"

  project_id            = var.project_id
  name                  = var.name
  subnet_name           = var.subnet_name
  region                = var.region
  subnet_cidr           = var.subnet_cidr
  private_services_cidr = var.private_services_cidr
}

output "network_name" {
  value = module.vpc.network_name
}

output "network_self_link" {
  value = module.vpc.network_self_link
}

output "subnet_name" {
  value = module.vpc.subnet_name
}

output "subnet_self_link" {
  value = module.vpc.subnet_self_link
}
