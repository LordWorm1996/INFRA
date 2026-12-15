terraform {
  backend "s3" {
    key          = "cloud-for-sss/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}
