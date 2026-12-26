project_id    = "REPLACE_WITH_PROD_PROJECT_ID"
bucket_name   = "myapp-prod-unique-suffix"
location      = "US"
force_destroy = false
versioning    = true
labels = {
  environment = "prod"
  managed_by  = "terraform"
}
