module "iam" {
  source = "../../modules/iam"

  project_id    = var.project_id
  account_id    = var.account_id
  display_name  = var.display_name
  project_roles = var.project_roles
}

output "service_account_email" {
  value = module.iam.service_account_email
}
