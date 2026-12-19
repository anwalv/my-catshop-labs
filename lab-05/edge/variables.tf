variable "docker_host" {
  description = "Docker daemon endpoint. CI sets it as TF_VAR_docker_host."
  type        = string
}

variable "port" {
  description = "The one host port this space was given."
  type        = number
}

variable "bind_ip" {
  description = "Host address the port is bound to."
  type        = string
  default     = "127.0.0.1"
}

variable "environments" {
  description = "Environments the front door routes to, one path prefix each."
  type        = list(string)
  default     = ["integration", "prod"]
}
