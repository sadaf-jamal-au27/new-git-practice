variable "project_id" {
  description = "Google Cloud project ID."
  type        = string
}

variable "name" {
  description = "VPC network name."
  type        = string
}

variable "subnet_name" {
  description = "Subnet name."
  type        = string
}

variable "region" {
  description = "Region in which to create the subnet."
  type        = string
}

variable "subnet_cidr" {
  description = "Primary subnet IPv4 range in CIDR notation."
  type        = string
}

variable "private_services_cidr" {
  description = "Reserved /16 IPv4 range for private service access."
  type        = string
}
