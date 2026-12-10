variable "environment" {
  type        = string
  description = "Short environment name."
  default     = "dev"
}

locals {
  prefix = "lz-${var.environment}"
}

output "prefix" {
  value = local.prefix
}
