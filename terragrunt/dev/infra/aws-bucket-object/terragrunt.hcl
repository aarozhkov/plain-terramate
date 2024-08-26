include "root" {
  path = find_in_parent_folders()
}
# include "aws-provider" {
#   path = find_in_parent_folders("aws_provider.hcl")
#   merge_strategy = "deep"
# }
terraform {
  source = "${get_path_to_repo_root()}//terraform-modules/aws-bucket-object"
}

generate "provider" {
  path = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents = <<EOF
provider "aws" {
  region = "${local.aws_region}"
  allowed_account_ids = ["${local.aws_org_id}"]
}
EOF
}
# Terragrunt assume role for us with this parameter
iam_role = "arn:aws:iam::${local.aws_org_id}:role/OrganizationAccountAccessRole"
locals {
  common_vars = yamldecode(file(find_in_parent_folders("env_vars.yaml")))
  aws_org_id = local.common_vars.aws_org_id
  aws_region      = local.common_vars.aws_region # <-- us-east-1
}

inputs = {
  # environment = include.env.locals.environment
  # bucket_name = include.env.locals.bucket_name
  # name = include.env.locals.name
  environment = local.common_vars.environment
  bucket_name = local.common_vars.bucket_name
  name = local.common_vars.name
}


