output "enabled_services" {
  description = "Names of the managed Google APIs."
  value       = sort([for service in google_project_service.enabled : service.service])
}
