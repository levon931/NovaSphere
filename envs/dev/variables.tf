variable "owner" {
  type = string
}
variable "environment" {
  type = string
  validation {
    condition     = contains(["dev", "prod"], var.environment) && var.environment == basename(abspath(path.root))
    error_message = "La valeur doit correspondre au dossier dev ou prod."
  }
}
variable "instance_type" {
  type = string
}
variable "vpc_cidr" {
  type = string
}
variable "edition" {
  type = string
}
variable "db_password" {
  description = "Secret applicatif de démonstration, sans base de données."
  type        = string
  sensitive   = true
  ephemeral   = true
  nullable    = false
}
variable "secret_revision" {
  type = number
  validation {
    condition     = var.secret_revision >= 1 && floor(var.secret_revision) == var.secret_revision
    error_message = "La révision est un entier positif."
  }
}
