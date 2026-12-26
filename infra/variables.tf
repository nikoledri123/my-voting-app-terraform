variable "name_prefix" {
  description = "Prefix used in AWS resource names"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{1,12}$", var.name_prefix))
    error_message = "name_prefix must contain only lowercase letters, digits, and hyphens, up to 12 characters."
  }
}

variable "env" {
  description = "Deployment environment: dev or prod"
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.env)
    error_message = "env must be either dev or prod."
  }
}

variable "vpc_cidr" {
  description = "CIDR range for the environment VPC"
  type        = string
}

variable "image_tag" {
  description = "Docker image tag used for all application services"
  type        = string
}
variable "option_a" {
  description = "First voting option"
  type        = string
  default     = "ביבי"
}

variable "option_b" {
  description = "Second voting option"
  type        = string
  default     = "אייזנקוט"
}
