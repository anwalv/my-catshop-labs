locals {
  prefix = "catshop-${var.env_name}"
}

resource "docker_network" "env" {
  name     = local.prefix
  internal = true
}

resource "docker_volume" "db_data" {
  name = "${local.prefix}-db-data"
}

resource "random_password" "db_admin" {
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

resource "docker_image" "app" {
  name         = var.image
  keep_locally = true
}

resource "docker_container" "db" {
  name    = "${local.prefix}-db"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_DB=catshop",
    "POSTGRES_PASSWORD=${random_password.db_admin.result}",
    "APP_DB_PASSWORD=${var.db_password}",
  ]

  upload {
    file    = "/docker-entrypoint-initdb.d/10-app-role.sh"
    content = file("${path.module}/init-app-role.sh")
  }

  volumes {
    volume_name    = docker_volume.db_data.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name = docker_network.env.name
  }

  # the server's docker daemon sets log_opts, not this file
  lifecycle {
    ignore_changes = [log_opts]
  }
}

resource "docker_container" "app" {
  count = var.app_replicas

  name     = "${local.prefix}-app-${count.index}"
  hostname = "${local.prefix}-app-${count.index}"
  image    = docker_image.app.image_id
  restart  = "unless-stopped"

  env = [
    "APP_ENV=${var.env_name}",
    "APP_SECRET=${var.app_secret}",
    "CAT_GREETING=${var.cat_greeting}",
    "LOG_LEVEL=${var.log_level}",
    "DATABASE_URL=postgresql://catshop:${urlencode(var.db_password)}@${docker_container.db.name}:5432/catshop",
    "IMAGE_DIGEST=${split("@", var.image)[1]}",
  ]

  networks_advanced {
    name = docker_network.env.name
  }

  lifecycle {
    ignore_changes = [log_opts]
  }
}

resource "docker_container" "proxy" {
  name    = "${local.prefix}-proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      backends = docker_container.app[*].name
    })
  }

  networks_advanced {
    name = docker_network.env.name
  }

  networks_advanced {
    name    = var.edge_network
    aliases = ["${var.env_name}-proxy"]
  }

  lifecycle {
    ignore_changes = [log_opts]
  }
}
