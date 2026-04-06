stack {
  name        = "my-service"
  description = "my-service"
  id          = "f5237e9c-df44-4ed7-9021-171328bc2675"
  watch = [
    "/terraform-modules/my-service/**",
    "/terraform-modules/gcp-password/**",
    "/terraform-modules/mymodule/**",
  ]
}
