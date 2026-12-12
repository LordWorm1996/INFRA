output "application_url" {
  value = "http://${aws_instance.application.public_ip}"
}

output "instance_id" {
  value = aws_instance.application.id
}

output "public_ip" {
  value = aws_instance.application.public_ip
}

output "s3_bucket_name" {
  value = aws_s3_bucket.files.bucket
}

output "aws_region" {
  value = var.aws_region
}
