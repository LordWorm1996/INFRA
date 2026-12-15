variable "region" {
  default = "eu-north-1"
}

variable "bucket_name" {
  default = "cloud-for-sss"
}

variable "app_path" {
  type    = string
  default = ""
}

variable "github_subjects" {
  type    = list(string)
  default = []
}

locals {
  deploy_app = var.app_path != ""
}
