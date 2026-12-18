variable "env_name" {
  description = "Environment name, used in every resource name."
  type        = string
}

variable "image" {
  description = "Application image, pinned by digest."
  type        = string

  validation {
    condition     = can(regex("^[^@]+@sha256:[0-9a-f]{64}$", var.image))
    error_message = "The image must be pinned by digest: name@sha256:<64 hex characters>."
  }
}

variable "edge_network" {
  description = "Network shared with the front door."
  type        = string
}

variable "app_replicas" {
  description = "How many application copies sit behind the proxy."
  type        = number
  default     = 2
}

variable "db_password" {
  description = "Password of the application's database role."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 8
    error_message = "DB_PASSWORD is missing or shorter than 8 characters. Set it as a secret of this GitHub Environment."
  }
}

variable "app_secret" {
  description = "Application secret."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.app_secret) >= 8
    error_message = "APP_SECRET is missing or shorter than 8 characters. Set it as a secret of this GitHub Environment."
  }
}

variable "cat_greeting" {
  description = "Greeting shown by /cats."
  type        = string

  validation {
    condition     = length(var.cat_greeting) > 0
    error_message = "CAT_GREETING is missing. Set it as a variable of this GitHub Environment."
  }
}

variable "log_level" {
  description = "Application log level."
  type        = string
}
