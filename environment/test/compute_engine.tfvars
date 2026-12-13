project_id        = "REPLACE_WITH_TEST_PROJECT_ID"
name              = "app-vm-test"
region            = "us-central1"
zone              = "us-central1-a"
machine_type      = "e2-micro"
network_name      = "app-vpc-test"
subnet_name       = "app-subnet-test"
boot_disk_image   = "projects/debian-cloud/global/images/family/debian-12"
boot_disk_size_gb = 20
tags              = ["app"]
labels = {
  environment = "test"
  managed_by  = "terraform"
}
