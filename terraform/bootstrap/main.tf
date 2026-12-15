terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
}

variable "create_bucket" {
  type    = bool
  default = true
}

variable "state_bucket" {
  type = string
}

resource "aws_s3_bucket" "terraform_state" {
  count         = var.create_bucket ? 1 : 0
  bucket        = var.state_bucket
  force_destroy = false

  tags = {
    Name      = "Cloud-for-SSS Terraform state"
    ManagedBy = "Terraform bootstrap"
  }
}

resource "aws_s3_bucket_versioning" "terraform_state" {
  count  = var.create_bucket ? 1 : 0
  bucket = aws_s3_bucket.terraform_state[0].id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  count  = var.create_bucket ? 1 : 0
  bucket = aws_s3_bucket.terraform_state[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "terraform_state" {
  count  = var.create_bucket ? 1 : 0
  bucket = aws_s3_bucket.terraform_state[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
