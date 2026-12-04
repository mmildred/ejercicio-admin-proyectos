output "project_id" {
  description = "ID del proyecto aprovisionado en Railway"
  value       = railway_project.gestor_proyectos.id
}

output "environment_id" {
  description = "ID del entorno de produccion en Railway"
  value       = railway_project.gestor_proyectos.default_environment.id
}

output "backend_service_id" {
  description = "ID del microservicio Backend"
  value       = railway_service.backend.id
}

output "backend_domain" {
  description = "Dominio publico generado para el Backend"
  value       = railway_service_domain.backend_domain.domain
}

output "frontend_service_id" {
  description = "ID del microservicio Frontend"
  value       = railway_service.frontend.id
}

output "frontend_domain" {
  description = "Dominio publico generado para el Frontend"
  value       = railway_service_domain.frontend_domain.domain
}
