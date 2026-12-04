output "prometheus_config_path" {
  description = "Ruta del archivo prometheus.yml generado declarativamente"
  value       = local_file.prometheus_config.filename
}

output "prometheus_url" {
  description = "URL de acceso a Prometheus"
  value       = "http://localhost:${var.prometheus_port}"
}

output "alertmanager_url" {
  description = "URL de acceso a Alertmanager"
  value       = "http://localhost:${var.alertmanager_port}"
}

output "grafana_url" {
  description = "URL de acceso a Grafana"
  value       = "http://localhost:${var.grafana_port}"
}

output "monitored_targets" {
  description = "Endpoints Cloud monitoreados por Prometheus"
  value = {
    backend_metrics  = "https://${var.backend_host}/actuator/prometheus"
    frontend_metrics = "https://${var.frontend_host}/actuator/prometheus"
  }
}
