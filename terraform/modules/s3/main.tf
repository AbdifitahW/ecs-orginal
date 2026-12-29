data "aws_caller_identity" "current" {
}

resource "aws_s3_bucket" "blobs" {
  bucket        = "${var.name}-blobs-${data.aws_caller_identity.current.account_id}"
  force_destroy = var.force_destroy
}

resource "aws_s3_bucket_versioning" "blobs" {
  bucket = aws_s3_bucket.blobs.id

  versioning_configuration {
    status = "Enabled"
  }

}

resource "aws_s3_bucket_lifecycle_configuration" "blobs" {
  bucket     = aws_s3_bucket.blobs.id
  depends_on = [aws_s3_bucket_versioning.blobs]

  rule {
    id     = "expired-old-versions"
    status = "Enabled"

    filter {}
    expiration {
      expired_object_delete_marker = true
    }
    noncurrent_version_expiration {
      noncurrent_days = 30
    }

  }

}

data "aws_iam_policy_document" "s3_blobs" {
  statement {
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.blobs.arn]
  }

  statement {
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:PutObjectAcl",
      "s3:DeleteObject",
    ]
    resources = ["${aws_s3_bucket.blobs.arn}/*"]
  }
}

resource "aws_iam_user" "s3" {
  name = "${var.name}-s3-user"
}

resource "aws_iam_user_policy" "s3_access" {
  policy = data.aws_iam_policy_document.s3_blobs.json
  user   = aws_iam_user.s3.name
  name   = "${var.name}-s3-user-policy"
}

resource "aws_iam_access_key" "s3" {
  user = aws_iam_user.s3.name
}

resource "aws_ssm_parameter" "s3_access_key_id" {
  name  = "/${var.name}/s3/access_key_id"
  type  = "SecureString"
  value = aws_iam_access_key.s3.id
}

resource "aws_ssm_parameter" "s3_secret_access_key" {
  name  = "/${var.name}/s3/secret_access_key"
  type  = "SecureString"
  value = aws_iam_access_key.s3.secret
}
