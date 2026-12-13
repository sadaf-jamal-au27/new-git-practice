module "cloud_storage" {
  source = "../../modules/cloud_storage"

  project_id    = var.project_id
  bucket_name   = var.bucket_name
  location      = var.location
  force_destroy = var.force_destroy
  versioning    = var.versioning
  labels        = var.labels
}

output "bucket_name" {
  value = module.cloud_storage.bucket_name
}

output "bucket_url" {
  value = module.cloud_storage.bucket_url
}
