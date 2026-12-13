project_id        = "REPLACE_WITH_PROD_PROJECT_ID"
name              = "app-vm-prod"
region            = "us-central1"
zone              = "us-central1-a"
machine_type      = "e2-standard-2"
network_name      = "app-vpc-prod"
subnet_name       = "app-subnet-prod"
boot_disk_image   = "projects/debian-cloud/global/images/family/debian-12"
boot_disk_size_gb = 50
tags              = ["app"]
labels = {
  environment = "prod"
  managed_by  = "terraform"
}
