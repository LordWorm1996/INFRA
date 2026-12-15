variable "app_path" {
  description = "Path to the APP folder; empty means infrastructure only"
  type        = string
  default     = ""
}

variable "python" {
  type    = string
  default = "python3"
}

locals {
  deploy_app = var.app_path != ""
  site_dir   = "${var.app_path}/APP"
  site_files = local.deploy_app ? fileset(local.site_dir, "*") : toset([])
  config_js  = local.deploy_app ? replace(file("${local.site_dir}/config.js"), "REPLACE_WITH_API_URL", aws_apigatewayv2_api.api.api_endpoint) : ""

  content_types = {
    html = "text/html"
    css  = "text/css"
    js   = "application/javascript"
    json = "application/json"
    svg  = "image/svg+xml"
    png  = "image/png"
    jpg  = "image/jpeg"
    ico  = "image/x-icon"
  }
}

resource "aws_s3_object" "site" {
  for_each     = local.site_files
  bucket       = aws_s3_bucket.frontend.id
  key          = each.value
  content_type = lookup(local.content_types, element(reverse(split(".", each.value)), 0), "application/octet-stream")
  content      = each.value == "config.js" ? local.config_js : null
  source       = each.value == "config.js" ? null : "${local.site_dir}/${each.value}"
  etag         = each.value == "config.js" ? md5(local.config_js) : filemd5("${local.site_dir}/${each.value}")
}

resource "terraform_data" "api" {
  count = local.deploy_app ? 1 : 0

  triggers_replace = [
    filemd5("${var.app_path}/API/app.py"),
    filemd5("${var.app_path}/API/requirements.txt"),
    aws_lambda_function.api.arn,
  ]

  provisioner "local-exec" {
    interpreter = [var.python, "${path.module}/deploy_api.py"]
    command     = "deploy"
    environment = {
      APP_PATH      = var.app_path
      FUNCTION_NAME = aws_lambda_function.api.function_name
    }
  }
}

resource "terraform_data" "refresh_cache" {
  count            = local.deploy_app ? 1 : 0
  triggers_replace = [for o in aws_s3_object.site : o.etag]

  provisioner "local-exec" {
    interpreter = ["aws", "cloudfront", "create-invalidation", "--distribution-id", aws_cloudfront_distribution.frontend.id, "--paths"]
    command     = "/*"
    environment = {
      AWS_PAGER = ""
    }
  }
}
