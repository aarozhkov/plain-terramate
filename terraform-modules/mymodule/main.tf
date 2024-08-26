# provider "random" {
#   # Configuration options
#   source = "hashicorp/random"
# }
resource "random_string" "random" {
  length           = 16
  special          = true
  override_special = "/@£$"
}


output "mymodule_string" {
  value = random_string.random.result
}
