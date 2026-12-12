
variable "region" {
  default = "eu-west-1"
}

variable "bucket_name" {
  default = "cloud-foir-sss"
}

variable "github_owner" {
  description = "Your GitHub username"
  type        = string
}

variable "infra_repo" {
  default = "cloud-foir-sss"
}

variable "app_repo" {
  default = "APP"
}
