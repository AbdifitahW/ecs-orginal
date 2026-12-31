output "acm_certificate_arn" {
  value       = aws_acm_certificate_validation.cert.certificate_arn
  description = "Fider Feedback certificate after validation completes"
}
