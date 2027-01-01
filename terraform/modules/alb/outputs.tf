output "target_group_arn" {
  value       = aws_lb_target_group.this.arn
  description = "ALB Target group for ECS tasks"
}
