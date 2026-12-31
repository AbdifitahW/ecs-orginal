resource "aws_acm_certificate" "cert" {
  domain_name       = var.fider_domain
  validation_method = "DNS"
  lifecycle {
    create_before_destroy = true
  }
  tags = { Name = "${var.name}-cert" }
}

resource "cloudflare_dns_record" "cert" {
  for_each = {
    for dvo in aws_acm_certificate.cert.domain_validation_options : dvo.domain_name => {

      name    = trimsuffix(dvo.resource_record_name, ".")
      content = trimsuffix(dvo.resource_record_value, ".")
      type    = dvo.resource_record_type
    }
  }
  type    = each.value.type
  content = each.value.content
  ttl     = 1
  zone_id = var.zone_id
  name    = each.value.name

}

resource "aws_acm_certificate_validation" "cert" {
  certificate_arn         = aws_acm_certificate.cert.arn
  validation_record_fqdns = [for record in cloudflare_dns_record.cert : record.name]

}


