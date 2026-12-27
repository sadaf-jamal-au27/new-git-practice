project_id    = "beyondthecloud-516809"
bucket_name   = "myapp-prod-unique-suffix"
location      = "US"
force_destroy = false
versioning    = true
labels = {
  environment = "prod"
  managed_by  = "terraform"
}
