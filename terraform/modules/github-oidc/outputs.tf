output "role_arn" {
  value       = aws_iam_role.fider.arn
  description = "Github Actions role ARN"

}
