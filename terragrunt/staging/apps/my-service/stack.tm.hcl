stack {
  name        = "my-service"
  description = "my-service"
  id          = "2c0da374-b51f-4f80-adde-1cd22a06af18"
  watch = [
    "/terraform-modules/my-service/**",
    "/terraform-modules/gcp-password/**",
    "/terraform-modules/mymodule/**",
  ]
}
