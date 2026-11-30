resource "aws_ssm_parameter" "application" {
  name             = "/novasphere/${var.environment}/app-token"
  type             = "SecureString"
  value_wo         = var.db_password
  value_wo_version = var.secret_revision
}
