variable "project_id" {
  description = "Google Cloud project ID."
  type        = string
}

variable "account_id" {
  description = "Service account ID (6-30 lowercase letters, digits, or hyphens)."
  type        = string
}

variable "display_name" {
  description = "Human-readable service account name."
  type        = string
}

variable "project_roles" {
  description = "Project roles granted to this service account."
  type        = list(string)
  default     = []
}
