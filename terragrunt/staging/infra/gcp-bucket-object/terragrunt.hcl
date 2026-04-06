include "root" {
  path = find_in_parent_folders()
}
terraform {
  source = "${get_path_to_repo_root()}//terraform-modules/gcp-bucket-object"
}

generate "provider" {
  path = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents = <<EOF
provider "google" {
  add_terraform_attribution_label = true
  default_labels = {
    environment = "${local.environment}"
  }
  project = "${local.gcp_project}"
  region  = "${local.gcp_region}"
}
EOF
}
locals {
  common_vars = yamldecode(file(find_in_parent_folders("env_vars.yaml")))
  environment = local.common_vars.environment
  gcp_project = local.common_vars.gcp_project
  gcp_region      = local.common_vars.gcp_region
}

inputs = {
  environment = local.common_vars.environment
  bucket_name = local.common_vars.bucket_name
  name = local.common_vars.name
  gcp_project = local.gcp_project
  gcp_region = local.gcp_region
}


