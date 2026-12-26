project_id    = "beyondthecloud-sadaf"
bucket_name   = "myapp-dev-unique-suffix"
location      = "US"
force_destroy = false
versioning    = true
labels = {
  environment = "dev"
  managed_by  = "terraform"
}
