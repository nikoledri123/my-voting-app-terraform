locals {
  resource_prefix = "${var.name_prefix}-${var.env}"

  common_tags = {
    Project     = "voting-app"
    Environment = var.env
    Owner       = var.name_prefix
  }
}
