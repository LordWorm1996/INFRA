output "app_public_ip" {
  value = aws_instance.app.public_ip
}
output "app_public_dns" {
  value = aws_instance.app.public_dns
}
output "app_url" {
  value = "http://${aws_instance.app.public_dns}"
}
output "s3_bucket_name" {
  value = aws_s3_bucket.files.bucket
}
output "aws_region" {
  value = var.aws_region
}
