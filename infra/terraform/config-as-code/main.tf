# =============================================================================
# Terraform Config-as-Code & Cloud Health Verification
# Genera declarativamente la configuracion de Prometheus y el manifiesto de
# despliegue, verificando ademas la salud real de los servicios Cloud Railway.
# =============================================================================

locals {
  monitoring_dir = abspath("${path.module}/../../../monitoring")
}

data "http" "backend_health" {
  count = var.verify_live_health ? 1 : 0
  url   = "https://${var.backend_host}/actuator/health"
  request_headers = {
    Accept = "application/json"
  }
  retry {
    attempts     = 3
    min_delay_ms = 1000
    max_delay_ms = 3000
  }
}

data "http" "frontend_health" {
  count = var.verify_live_health ? 1 : 0
  url   = "https://${var.frontend_host}/actuator/health"
  request_headers = {
    Accept = "application/json"
  }
  retry {
    attempts     = 3
    min_delay_ms = 1000
    max_delay_ms = 3000
  }
}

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

resource "local_file" "deployment_manifest" {
  filename = "${local.monitoring_dir}/deployment-manifest.json"
  content = jsonencode({
    project     = "admin-proyectos"
    environment = var.environment
    managed_by  = "terraform"
    services = {
      backend = {
        url          = "https://${var.backend_host}"
        health_url   = "https://${var.backend_host}/actuator/health"
        metrics_url  = "https://${var.backend_host}/actuator/prometheus"
        health_code  = var.verify_live_health ? data.http.backend_health[0].status_code : null
        java_version = "21"
      }
      frontend = {
        url          = "https://${var.frontend_host}"
        health_url   = "https://${var.frontend_host}/actuator/health"
        metrics_url  = "https://${var.frontend_host}/actuator/prometheus"
        health_code  = var.verify_live_health ? data.http.frontend_health[0].status_code : null
        java_version = "21"
      }
    }
  })
}
