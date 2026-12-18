terraform {
  backend "s3" {
    key          = "cloud-for-sss-123/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}
