output "s3_bucket" {
  description = "Fider S3 bucket store"
  value       = aws_s3_bucket.blobs.bucket

}
output "s3_access_key_id_arn" {
  description = "Fider S3 user access key ID ARN"
  value       = aws_ssm_parameter.s3_access_key_id.arn
}

output "s3_secret_access_key_arn" {
  description = "Fider S3 user access key secret ARN"
  value       = aws_ssm_parameter.s3_secret_access_key.arn

}
