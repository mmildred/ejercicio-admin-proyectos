# =============================================================================
# Infraestructura como Codigo (IaC) - Stack de Observabilidad y Monitoreo
# Aprovisiona configuracion declarativa + Red + Volumenes + Prometheus +
# Alertmanager + Grafana apuntando a los microservicios desplegados en Railway.
# =============================================================================

locals {
  monitoring_dir = abspath("${path.module}/../../../monitoring")
}

# 1. Generacion declarativa e idempotente de prometheus.yml desde IaC
resource "local_file" "prometheus_config" {
  filename = "${local.monitoring_dir}/prometheus/prometheus.yml"
  content  = <<-EOT
    global:
      scrape_interval: ${var.scrape_interval}
      evaluation_interval: ${var.scrape_interval}
      external_labels:
        project: 'admin-proyectos'
        environment: '${var.environment}'

    alerting:
      alertmanagers:
        - static_configs:
            - targets: ['alertmanager:9093']

    rule_files:
      - '/etc/prometheus/alert_rules.yml'

    scrape_configs:
      - job_name: 'prometheus'
        static_configs:
          - targets: ['localhost:9090']

      - job_name: 'gestor-backend-railway'
        metrics_path: '/actuator/prometheus'
        scheme: 'https'
        scrape_timeout: 10s
        static_configs:
          - targets: ['${var.backend_host}']
            labels:
              service: 'backend'
              platform: 'railway'

      - job_name: 'gestor-frontend-railway'
        metrics_path: '/actuator/prometheus'
        scheme: 'https'
        scrape_timeout: 10s
        static_configs:
          - targets: ['${var.frontend_host}']
            labels:
              service: 'frontend'
              platform: 'railway'
  EOT
}

# 2. Red Docker aislada para el stack de observabilidad
resource "docker_network" "observability_net" {
  count = var.deploy_containers ? 1 : 0
  name  = "gestor-observability-net"
}

# 3. Volumenes persistentes para series temporales y tableros
resource "docker_volume" "prometheus_data" {
  count = var.deploy_containers ? 1 : 0
  name  = "gestor_prometheus_data"
}

resource "docker_volume" "grafana_data" {
  count = var.deploy_containers ? 1 : 0
  name  = "gestor_grafana_data"
}

# 4. Imagenes versionadas (inmutabilidad y reproducibilidad)
resource "docker_image" "prometheus" {
  count        = var.deploy_containers ? 1 : 0
  name         = "prom/prometheus:v2.51.2"
  keep_locally = true
}

resource "docker_image" "alertmanager" {
  count        = var.deploy_containers ? 1 : 0
  name         = "prom/alertmanager:v0.27.0"
  keep_locally = true
}

resource "docker_image" "grafana" {
  count        = var.deploy_containers ? 1 : 0
  name         = "grafana/grafana:10.4.2"
  keep_locally = true
}

# 5. Contenedor Alertmanager
resource "docker_container" "alertmanager" {
  count   = var.deploy_containers ? 1 : 0
  name    = "gestor-alertmanager"
  image   = docker_image.alertmanager[0].image_id
  restart = "unless-stopped"

  ports {
    internal = 9093
    external = var.alertmanager_port
  }

  volumes {
    host_path      = "${local.monitoring_dir}/alertmanager/alertmanager.yml"
    container_path = "/etc/alertmanager/alertmanager.yml"
    read_only      = true
  }

  networks_advanced {
    name = docker_network.observability_net[0].name
  }
}

# 6. Contenedor Prometheus
resource "docker_container" "prometheus" {
  count   = var.deploy_containers ? 1 : 0
  name    = "gestor-prometheus"
  image   = docker_image.prometheus[0].image_id
  restart = "unless-stopped"

  depends_on = [local_file.prometheus_config, docker_container.alertmanager]

  command = [
    "--config.file=/etc/prometheus/prometheus.yml",
    "--storage.tsdb.path=/prometheus",
    "--web.enable-lifecycle"
  ]

  ports {
    internal = 9090
    external = var.prometheus_port
  }

  volumes {
    host_path      = "${local.monitoring_dir}/prometheus/prometheus.yml"
    container_path = "/etc/prometheus/prometheus.yml"
    read_only      = true
  }

  volumes {
    host_path      = "${local.monitoring_dir}/prometheus/alert_rules.yml"
    container_path = "/etc/prometheus/alert_rules.yml"
    read_only      = true
  }

  volumes {
    volume_name    = docker_volume.prometheus_data[0].name
    container_path = "/prometheus"
  }

  networks_advanced {
    name = docker_network.observability_net[0].name
  }
}

# 7. Contenedor Grafana con Datasource y Dashboard auto-provisionados
resource "docker_container" "grafana" {
  count   = var.deploy_containers ? 1 : 0
  name    = "gestor-grafana"
  image   = docker_image.grafana[0].image_id
  restart = "unless-stopped"

  depends_on = [docker_container.prometheus]

  env = [
    "GF_SECURITY_ADMIN_USER=${var.grafana_admin_user}",
    "GF_SECURITY_ADMIN_PASSWORD=${var.grafana_admin_password}",
    "GF_USERS_ALLOW_SIGN_UP=false"
  ]

  ports {
    internal = 3000
    external = var.grafana_port
  }

  volumes {
    volume_name    = docker_volume.grafana_data[0].name
    container_path = "/var/lib/grafana"
  }

  volumes {
    host_path      = "${local.monitoring_dir}/grafana/provisioning"
    container_path = "/etc/grafana/provisioning"
    read_only      = true
  }

  volumes {
    host_path      = "${local.monitoring_dir}/grafana/dashboards"
    container_path = "/var/lib/grafana/dashboards"
    read_only      = true
  }

  networks_advanced {
    name = docker_network.observability_net[0].name
  }
}
