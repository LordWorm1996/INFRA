variable "region" {
  default = "eu-north-1"
}

variable "bucket_name" {
  default = "cloud-foir-sss"
}

variable "github_subjects" {
  type    = list(string)
  default = []
}

variable "infra_repo" {
  default = "cloud-for-sss"
}

variable "app_repo" {
  default = "APP"
}
