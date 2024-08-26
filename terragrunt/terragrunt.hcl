remote_state {
  backend = "gcs"
  generate = {
    path      = "terragrunt_backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    bucket = "terraform-ops-dremio"
    prefix = "terraform/plain-terragrunt/${path_relative_to_include()}"
  }
}
