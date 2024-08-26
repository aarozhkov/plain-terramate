variable "name" {
  type        = string
  description = "Name of project"
}

variable "bucket_name" {
  type        = string
  description = "The name of the TF CI/CD POC S3 bucket"
}

variable "content" {
  type        = string
  description = "The content of the object"
  default     = "test-tf-cicd-object"
}

module "gcp-tf-bucket" {
  source     = "terraform-google-modules/cloud-storage/google//modules/simple_bucket"
  version    = "~> 6.0"
  project_id = var.gcp_project
  name       = format("%s-%s-tf-cicd-bucket", var.bucket_name, var.environment)
  location   = var.gcp_region
  labels     = var.labels
}

resource "google_storage_bucket_object" "gcp-tf-object" {
  name = format("%s-%s-test-tf-cicd-object", var.name, var.environment)

  content = jsonencode({ data : var.content, environment : var.environment, name : var.name })
  bucket  = module.gcp-tf-bucket.name
}
output "obeject_id" {
  value = google_storage_bucket_object.gcp-tf-object.name
}
