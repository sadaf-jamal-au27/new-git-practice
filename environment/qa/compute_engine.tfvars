project_id        = "REPLACE_WITH_QA_PROJECT_ID"
name              = "app-vm-qa"
region            = "us-central1"
zone              = "us-central1-a"
machine_type      = "e2-small"
network_name      = "app-vpc-qa"
subnet_name       = "app-subnet-qa"
boot_disk_image   = "projects/debian-cloud/global/images/family/debian-12"
boot_disk_size_gb = 20
tags              = ["app"]
labels = {
  environment = "qa"
  managed_by  = "terraform"
}
