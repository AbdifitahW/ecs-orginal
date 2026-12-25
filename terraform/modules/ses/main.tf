resource "aws_sesv2_email_identity" "this" {
  email_identity = var.domain
  tags           = { Name = "${var.name}-email-identity" }

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_sesv2_email_identity_mail_from_attributes" "this" {
  email_identity   = aws_sesv2_email_identity.this.email_identity
  mail_from_domain = var.mail_from_domain

}
