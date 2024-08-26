variable "gcp_project" {
  description = "GCP project"
  type        = string
}

variable "gcp_region" {
  description = "GCP region"
  type        = string
}

variable "environment" {
  type        = string
  description = "DC environment name"
}

variable "labels" {
  type        = map(string)
  description = "Labels to apply to all GCP resources"
  default     = {}
}
