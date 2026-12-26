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
  default     = "POSTGRES_15"
}

variable "tier" {
  description = "Cloud SQL machine tier."
  type        = string
  default     = "db-custom-1-3840"
}

variable "disk_size_gb" {
  description = "Initial data disk size in GB."
  type        = number
  default     = 20
}

variable "availability_type" {
  description = "Availability type: ZONAL or REGIONAL."
  type        = string
  default     = "ZONAL"
}

variable "deletion_protection" {
  description = "Whether to prevent accidental instance deletion."
  type        = bool
  default     = true
}

variable "network_name" {
  description = "VPC network name with private service access configured."
  type        = string
}

variable "database_name" {
  description = "Database to create in the Cloud SQL instance."
  type        = string
}
