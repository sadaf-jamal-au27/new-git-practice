variable "project_id" {
  description = "Google Cloud project ID."
  type        = string
}

variable "services" {
  description = "Google APIs to enable for the project."
  type        = list(string)
}
