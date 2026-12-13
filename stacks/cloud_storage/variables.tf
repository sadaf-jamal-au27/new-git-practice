variable "project_id" {
  description = "Google Cloud project ID."
  type        = string
}

variable "bucket_name" {
  description = "Globally unique Cloud Storage bucket name."
  type        = string
}

variable "location" {
  description = "Cloud Storage bucket location."
  type        = string
}

variable "force_destroy" {
  description = "Whether to delete objects when destroying the bucket."
  type        = bool
}

variable "versioning" {
  description = "Whether to retain object generations."
  type        = bool
}

variable "labels" {
  description = "Labels applied to the bucket."
  type        = map(string)
}
