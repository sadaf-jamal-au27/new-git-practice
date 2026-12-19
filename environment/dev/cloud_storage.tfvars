project_id    = "REPLACE_WITH_DEV_PROJECT_ID"
bucket_name   = "myapp-dev-unique-suffix"
location      = "US"
force_destroy = false
versioning    = true
labels = {
  environment = "dev"
  managed_by  = "terraform"
}
