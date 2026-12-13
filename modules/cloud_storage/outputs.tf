output "bucket_name" {
  description = "Name of the bucket."
  value       = google_storage_bucket.this.name
}

output "bucket_url" {
  description = "Google Cloud Storage URL for the bucket."
  value       = google_storage_bucket.this.url
}
