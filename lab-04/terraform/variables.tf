variable "docker_host" {
  description = "Docker daemon endpoint. CI sets it as TF_VAR_docker_host."
  type        = string
}

variable "port" {
  description = "Host port the proxy publishes."
  type        = number
  default     = 8080
}

variable "bind_ip" {
  description = "Host address the proxy port is bound to."
  type        = string
  default     = "127.0.0.1"
}

variable "public_url" {
  description = "Public address of the stack. CI sets it as TF_VAR_public_url."
  type        = string
  default     = ""
}

variable "name_prefix" {
  description = "Prefix for every container, network and volume name."
  type        = string
  default     = "catshop"
}

variable "web_replicas" {
  description = "How many web copies sit behind the proxy."
  type        = number
  default     = 2
}
