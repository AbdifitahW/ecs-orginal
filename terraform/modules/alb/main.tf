resource "aws_lb" "this" {
  name               = "${var.name}-alb"
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  internal           = false
  subnets            = var.public_subnet_ids

  tags = { Name = "${var.name}-alb" }
}
resource "aws_lb_target_group" "this" {
  name        = "${var.name}-alb-tg"
  port        = 3000
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = var.vpc_id
  health_check {
    path    = "/_health"
    matcher = "200"
  }

  tags = { Name = "${var.name}-alb-tg" }
}

resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.this.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-Res-FIPS-PQ-2025-09"
  certificate_arn   = var.acm_certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this.arn
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type = "redirect"
    redirect {
      status_code = "HTTP_301"
      port        = "443"
      protocol    = "HTTPS"
    }
  }

}
resource "cloudflare_dns_record" "alb" {
  type    = "CNAME"
  content = aws_lb.this.dns_name
  ttl     = 1
  zone_id = var.zone_id
  name    = var.domain_name
}


