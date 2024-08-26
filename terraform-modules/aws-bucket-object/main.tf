variable "name" {
  type        = string
  description = "Name of project"
}

variable "bucket_name" {
  type        = string
  description = "The name of the TF CI/CD POC S3 bucket"
}

variable "content" {
  type        = string
  description = "The content of the object"
  default     = "test-tf-cicd-object1"
}


variable "tags" {
  type        = map(string)
  description = "Tags to apply to all AWS resources"
  default     = {}
}

module "aws-tf-bucket" {
  source = "terraform-aws-modules/s3-bucket/aws"

  bucket = format("%s-%s-tf-cicd-bucket", var.bucket_name, var.environment)

}

module "aws-tf-object" {
  source = "terraform-aws-modules/s3-bucket/aws//modules/object"

  bucket = module.aws-tf-bucket.s3_bucket_id
  key    = format("%s-%s-test-tf-cicd-object", var.name, var.environment)

  content = jsonencode({ data : var.content, environment : var.environment, name : var.name })

  cache_control    = "public; max-age=1200"
  content_encoding = "gzip"
  content_language = "en-US"
  content_type     = "application/json"
  tags             = var.tags

}

output "obeject_id" {
  value = module.aws-tf-object.s3_object_id
}
