ephemeral "random_password" "jwt" {
  special = false
  length  = 64
}

resource "aws_ssm_parameter" "jwt" {
  name             = "/${var.name}/app/jwt"
  type             = "SecureString"
  value_wo         = ephemeral.random_password.jwt.result
  value_wo_version = var.jwt_secret_version

}
