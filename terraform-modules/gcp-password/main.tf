variable "project" {
  description = "GCP project"
  type        = string
}

variable "region" {
  description = "GCP region"
  default     = "us-west1"
}

variable "name" {
  description = "Name of the secret"
  type        = string
}

resource "google_secret_manager_secret" "dcs-secrets" {
  replication {
    auto {}
  }
  secret_id = "dremio-${var.name}"
  project   = var.project
}

output "secret_name" {
  value = google_secret_manager_secret.dcs-secrets.name
}
