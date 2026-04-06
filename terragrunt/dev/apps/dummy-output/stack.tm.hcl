stack {
  name        = "dummy-output"
  description = "dummy-output"
  after       = ["/terragrunt/dev/apps/my-service", "/terragrunt/dev/infra/aws-bucket-object", "/terragrunt/dev/infra/gcp-bucket-object"]
  id          = "630c6cb7-eabd-48a8-bd70-432bccee53f9"
  watch = [
    "/terraform-modules/dummy-output/**",
  ]
}
