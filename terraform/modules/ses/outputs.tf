output "ses_access_key_id_arn" {
  description = "Fider SES user access key ID ARN"
  value       = aws_ssm_parameter.ses_access_key_id.arn
}

output "ses_secret_access_key_arn" {
  description = "Fider SES user access key secret ARN"
  value       = aws_ssm_parameter.ses_secret_access_key.arn

}
