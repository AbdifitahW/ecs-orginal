resource "aws_sesv2_email_identity" "this" {
  email_identity = var.domain
  tags           = { Name = "${var.name}-email-identity" }

  lifecycle {
    prevent_destroy = true
  }

  configuration_set_name = aws_sesv2_configuration_set.this.configuration_set_name
}

resource "aws_sesv2_email_identity_mail_from_attributes" "this" {
  email_identity   = aws_sesv2_email_identity.this.email_identity
  mail_from_domain = var.mail_from_domain

}

resource "aws_sesv2_configuration_set" "this" {
  configuration_set_name = "${var.name}-ses"

  reputation_options {
    reputation_metrics_enabled = true
  }

  sending_options {
    sending_enabled = true
  }

  delivery_options {
    max_delivery_seconds = 50400
    tls_policy           = "OPTIONAL"
  }
}
