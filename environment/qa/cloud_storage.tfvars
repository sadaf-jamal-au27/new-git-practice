project_id    = "REPLACE_WITH_QA_PROJECT_ID"
bucket_name   = "myapp-qa-unique-suffix"
location      = "US"
force_destroy = false
versioning    = true
labels = {
  environment = "qa"
  managed_by  = "terraform"
}
