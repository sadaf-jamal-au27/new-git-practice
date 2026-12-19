variable "project_id" {
  description = "Google Cloud project ID."
  type        = string
}

variable "name" {
  description = "Compute Engine instance name."
  type        = string
}

variable "region" {
  description = "Region containing the subnet."
  type        = string
}

variable "zone" {
  description = "Zone in which to create the instance."
  type        = string
}

variable "machine_type" {
  description = "Compute Engine machine type."
  type        = string
  default     = "e2-micro"
}

variable "network_name" {
  description = "Name of the VPC network created by the VPC module."
  type        = string
}

variable "subnet_name" {
  description = "Name of the subnet created by the VPC module."
  type        = string
}

variable "boot_disk_image" {
  description = "Boot disk image or image family."
  type        = string
  default     = "projects/debian-cloud/global/images/family/debian-12"
}

variable "boot_disk_size_gb" {
  description = "Boot disk size in GB."
  type        = number
  default     = 20
}

variable "tags" {
  description = "Network tags for the instance."
  type        = list(string)
  default     = []
}

variable "labels" {
  description = "Labels applied to the instance."
  type        = map(string)
  default     = {}
}

variable "service_account_email" {
  description = "Optional service account email for the instance."
  type        = string
  default     = null
  nullable    = true
}
