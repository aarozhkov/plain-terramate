include "root" {
  path = find_in_parent_folders()
}
terraform {
  source = "${get_path_to_repo_root()}//terraform-modules/dummy-output"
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
provider "aws" {
  region = "${local.aws_region}"
  allowed_account_ids = ["${local.aws_org_id}"]
}
}
EOF
}
# Terragrunt assume role for us with this parameter
iam_role = "arn:aws:iam::${local.aws_org_id}:role/OrganizationAccountAccessRole"

dependency "aws-bucket" {
config_path = "${path_relative_from_include()}/dev/infra/aws-bucket-object"
}
dependency "gcp-bucket" {
config_path = "${path_relative_from_include()}/dev/infra/gcp-bucket-object"
}

dependency "my-service" {
config_path = "${path_relative_from_include()}/dev/apps/my-service"
}

locals {
  common_vars = yamldecode(file(find_in_parent_folders("env_vars.yaml")))
  environment = local.common_vars.environment
  aws_org_id = local.common_vars.aws_org_id
  aws_region      = local.common_vars.aws_region # <-- us-east-1
  gcp_project = local.common_vars.gcp_project
  gcp_region      = local.common_vars.gcp_region
}

inputs = {
  environment = local.common_vars.environment
  bucket_name = local.common_vars.bucket_name
  name = local.common_vars.name
  gcp_project = local.gcp_project
  gcp_region = local.gcp_region
  aws-bucket-name = dependency.aws-bucket.outputs.obeject_id
  gcp-bucket-name = dependency.gcp-bucket.outputs.obeject_id
  myservice = dependency.my-service.outputs.bucket_name
}


