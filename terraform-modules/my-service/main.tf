locals {
  friendly_name = format("my-service-%s-%s", var.name, var.environment)
}
data "google_project" "current" {
}

variable "bucket_location" {
  description = "Bucket location"
  type        = string
  default     = "US"
}

variable "name" {
  description = "Name of service"
  type        = string
}
module "gcp-password" {
  source  = "../../terraform-modules/gcp-password"
  project = var.gcp_project
  region  = var.gcp_region
  name    = local.friendly_name
}

module "mymodule" {
  source = "../../terraform-modules/mymodule"
}


resource "google_storage_bucket" "myservice-bucket" {
  project                     = var.gcp_project
  location                    = var.bucket_location
  name                        = local.friendly_name
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  versioning {
    enabled = false
  }
}

resource "google_storage_bucket_object" "gcp-tf-object" {
  name = format("%s-%s-test-tf-cicd-object", var.name, var.environment)

  content = jsonencode({ data : module.mymodule.mymodule_string, environment : var.environment, name : var.name })
  bucket  = google_storage_bucket.myservice-bucket.name
}

resource "google_storage_bucket_iam_binding" "myservice-bucket-iam-binding" {
  bucket = google_storage_bucket.myservice-bucket.name
  role   = "roles/storage.admin"
  members = [
    "serviceAccount:${google_service_account.dc-myservice-service.email}",
  ]
}

resource "google_service_account" "dc-myservice-service" {
  account_id   = format("dcs-%s-%s", var.name, var.environment)
  description  = "TF CI/CD tools testing"
  display_name = "dc-myservice-service"
}

output "bucket_name" {
  value = google_storage_bucket.myservice-bucket.name
}

output "service_account_email" {
  value = google_service_account.dc-myservice-service.email
}

output "google_project_id" {
  value = data.google_project.current.project_id
}
