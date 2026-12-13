variable "project_id" {
  description = "Google Cloud project ID."
  type        = string
}

variable "name" {
  description = "Cloud SQL instance name."
  type        = string
}

variable "region" {
  description = "Region in which to create the SQL instance."
  type        = string
}

variable "database_version" {
  description = "Cloud SQL database engine version."
  type        = string
}

variable "tier" {
  description = "Cloud SQL machine tier."
  type        = string
}

variable "disk_size_gb" {
  description = "Initial data disk size in GB."
  type        = number
}

variable "availability_type" {
  description = "Availability type: ZONAL or REGIONAL."
  type        = string
}

variable "deletion_protection" {
  description = "Whether to prevent accidental instance deletion."
  type        = bool
}

variable "network_name" {
  description = "VPC network name with private service access configured."
  type        = string
}

variable "database_name" {
  description = "Database to create in the Cloud SQL instance."
  type        = string
}
