variable "docker_host" {
  description = "Docker daemon endpoint. CI sets it as TF_VAR_docker_host."
  type        = string
}

variable "image" {
  description = "Application image as name@sha256:digest, handed over by the pipeline."
  type        = string
}

variable "db_password" {
  description = "From the environment secret DB_PASSWORD."
  type        = string
  sensitive   = true
}

variable "app_secret" {
  description = "From the environment secret APP_SECRET."
  type        = string
  sensitive   = true
}

variable "cat_greeting" {
  description = "From the environment variable CAT_GREETING."
  type        = string
}
