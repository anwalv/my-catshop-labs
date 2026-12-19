output "url" {
  description = "Where the stack answers."
  value       = var.public_url != "" ? trimsuffix(var.public_url, "/") : "http://${var.bind_ip}:${var.port}"
}

output "web_copies" {
  description = "Names of the web copies the proxy balances across."
  value       = docker_container.web[*].name
}

output "upstream_block" {
  description = "The upstream pool as rendered into the proxy configuration."
  value       = local.upstream_block
}
