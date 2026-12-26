project_id    = "REPLACE_WITH_TEST_PROJECT_ID"
bucket_name   = "myapp-test-unique-suffix"
location      = "US"
force_destroy = false
versioning    = true
labels = {
  environment = "test"
  managed_by  = "terraform"
}
