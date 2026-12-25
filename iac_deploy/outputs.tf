output "instance_public_dns" {
  value = aws_instance.server_ml_api[*].public_dns
}

output "ec2_public_ips" {
  description = "Public IP addresses of the Flask instances"
  value       = aws_instance.server_ml_api[*].public_ip
}

output "s3_bucket_name" {
  description = "S3 bucket used to store the Flask application"
  value       = aws_s3_bucket.bucket_flask.bucket
}