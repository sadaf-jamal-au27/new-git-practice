project_id        = "REPLACE_WITH_DEV_PROJECT_ID"
name              = "app-vm-dev"
region            = "us-central1"
zone              = "us-central1-a"
machine_type      = "e2-micro"
network_name      = "app-vpc-dev"
subnet_name       = "app-subnet-dev"
boot_disk_image   = "projects/debian-cloud/global/images/family/debian-12"
boot_disk_size_gb = 20
tags              = ["app"]
labels = {
  environment = "dev"
  managed_by  = "terraform"
}
