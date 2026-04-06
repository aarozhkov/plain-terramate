stack {
  name        = "dummy-output"
  description = "dummy-output"
  after       = ["/terragrunt/dev/apps/my-service", "/terragrunt/dev/infra/aws-bucket-object", "/terragrunt/dev/infra/gcp-bucket-object"]
  id          = "c5c9624b-1a28-46b3-aab6-53e4fb0adf38"
  watch = [
    "/terraform-modules/dummy-output/**",
  ]
}
