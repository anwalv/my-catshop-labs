terraform {
  required_version = ">= 1.9.0, < 2.0.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "3.9.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.6.3"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

locals {
  web_names = [for i in range(var.web_replicas) : "${var.name_prefix}-web-${i}"]

  proxy_conf = templatefile("${path.module}/nginx.conf.tftpl", {
    backends = docker_container.web[*].name
  })

  upstream_block = regex("(?s)upstream web \\{.*?\\}", local.proxy_conf)
}

resource "docker_network" "app" {
  name = "${var.name_prefix}-net"
}

resource "docker_volume" "db_data" {
  name = "${var.name_prefix}-db-data"
}

resource "random_password" "db" {
  length  = 24
  special = false
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_container" "db" {
  name    = "${var.name_prefix}-db"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_DB=catshop",
    "POSTGRES_USER=catshop",
    "POSTGRES_PASSWORD=${random_password.db.result}",
  ]

  volumes {
    volume_name    = docker_volume.db_data.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name    = docker_network.app.name
    aliases = ["db"]
  }

  # the server's docker daemon sets log_opts, not this file
  lifecycle {
    ignore_changes = [log_opts]
  }
}

resource "docker_container" "web" {
  count = var.web_replicas

  name     = local.web_names[count.index]
  hostname = local.web_names[count.index]
  image    = docker_image.nginx.image_id
  restart  = "unless-stopped"

  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = file("${path.module}/web.conf")
  }

  networks_advanced {
    name = docker_network.app.name
  }

  # the server's docker daemon sets log_opts, not this file
  lifecycle {
    ignore_changes = [log_opts]
  }
}

resource "docker_container" "proxy" {
  name    = "${var.name_prefix}-proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = local.proxy_conf
  }

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }

  networks_advanced {
    name = docker_network.app.name
  }

  # the server's docker daemon sets log_opts, not this file
  lifecycle {
    ignore_changes = [log_opts]
  }
}
