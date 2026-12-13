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
}

variable "network_name" {
  description = "VPC network name."
  type        = string
}

variable "subnet_name" {
  description = "Subnet name."
  type        = string
}

variable "boot_disk_image" {
  description = "Boot disk image or image family."
  type        = string
}

variable "boot_disk_size_gb" {
  description = "Boot disk size in GB."
  type        = number
}

variable "tags" {
  description = "Network tags for the instance."
  type        = list(string)
}

variable "labels" {
  description = "Labels applied to the instance."
  type        = map(string)
}

variable "service_account_email" {
  description = "Optional service account email for the instance."
  type        = string
  default     = null
  nullable    = true
}
