output "prometheus_config_file" {
  description = "Ruta del archivo prometheus.yml generado por Terraform"
  value       = local_file.prometheus_config.filename
}

output "deployment_manifest_file" {
  description = "Ruta del manifiesto JSON de despliegue generado por Terraform"
  value       = local_file.deployment_manifest.filename
}

output "backend_health_status" {
  description = "Codigo HTTP de salud del Backend en Railway"
  value       = var.verify_live_health ? data.http.backend_health[0].status_code : null
}

output "frontend_health_status" {
  description = "Codigo HTTP de salud del Frontend en Railway"
  value       = var.verify_live_health ? data.http.frontend_health[0].status_code : null
}
