variable "environment" {
  type        = string
  description = "Short environment name."
  default     = "prod"
}

locals {
  prefix = "lz-${var.environment}"
}

output "prefix" {
  value = local.prefix
}
