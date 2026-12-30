output "jwt_secret" {
  description = "JWT Signing key SSM Parameter ARN"
  value       = aws_ssm_parameter.jwt.arn

}
