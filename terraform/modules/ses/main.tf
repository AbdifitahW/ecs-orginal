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

resource "aws_iam_user" "ses" {
  name = "${var.name}-ses-user"
}

data "aws_iam_policy_document" "ses_send" {
  statement {
    effect    = "Allow"
    actions   = ["ses:SendEmail"]
    resources = [aws_sesv2_email_identity.this.arn, aws_sesv2_configuration_set.this.arn]
  }

  statement {
    effect    = "Allow"
    actions   = ["ses:ListSuppressedDestinations"]
    resources = ["*"]
  }
}

resource "aws_iam_user_policy" "ses_send" {
  policy = data.aws_iam_policy_document.ses_send.json
  user   = aws_iam_user.ses.name
  name   = "${var.name}-ses-user-policy"
}

resource "aws_iam_access_key" "ses" {
  user = aws_iam_user.ses.name
}

resource "aws_ssm_parameter" "ses_access_key_id" {
  name  = "/${var.name}/ses/access_key_id"
  type  = "SecureString"
  value = aws_iam_access_key.ses.id
}

resource "aws_ssm_parameter" "ses_secret_access_key" {
  name  = "/${var.name}/ses/secret_access_key"
  type  = "SecureString"
  value = aws_iam_access_key.ses.secret
}
