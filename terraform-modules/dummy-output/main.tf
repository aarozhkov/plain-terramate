variable "aws-bucket-name" {
  type        = string
  description = "The name of the TF CI/CD POC S3 bucket"
}

variable "gcp-bucket-name" {
  type        = string
  description = "The name of the TF CI/CD POC GCP bucket"
}

variable "myservice" {
  type        = string
  description = "My service"
}

locals {
  report = {
    aws       = var.aws-bucket-name
    gcp       = var.gcp-bucket-name
    myservice = var.myservice

  }
}

# data "template_file" "report" {
#   for_each = local.report
#   template = file("${path.root}/template.tpl")
#   vars = {
#     data_name = each.key
#     output    = each.value
#   }
# }
#
# resource "null_resource" "print" {
#   for_each = var.print_secrets_report_enabled ? data.template_file.secrets_report : {}
#
#   triggers = {
#     weather_report = data.template_file.secret_report[*].rendered
#   }
#
#   provisioner "local-exec" {
#     command = "echo '${data.template_file.secret_report[each.key].rendered}'"
#   }
# }

output "gcp_secret_id" {
  value = local.report
}
