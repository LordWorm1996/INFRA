terraform {
  backend "s3" {
    key          = "cloud-sss/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}
