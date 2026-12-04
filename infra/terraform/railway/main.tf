# =============================================================================
# Infraestructura como Codigo (IaC) - Despliegue Cloud en Railway
# Proyecto: Gestor de Proyectos (Backend Java 21 + Frontend Java 21 + MySQL)
# =============================================================================

resource "railway_project" "gestor_proyectos" {
  name = var.project_name

  default_environment = {
    name = var.environment_name
  }
}

# -----------------------------------------------------------------------------
# Servicio 1: Microservicio Backend REST API (Ejercicio5MyAPIGestor)
# -----------------------------------------------------------------------------
resource "railway_service" "backend" {
  name               = "backend"
  project_id         = railway_project.gestor_proyectos.id
  source_repo        = var.github_repo
  source_repo_branch = var.github_branch
  root_directory     = "Ejercicio5MyAPIGestor"
}

resource "railway_variable_collection" "backend_vars" {
  environment_id = railway_project.gestor_proyectos.default_environment.id
  service_id     = railway_service.backend.id

  variables = [
    {
      name  = "DB_HOST"
      value = var.db_host
    },
    {
      name  = "DB_PORT"
      value = var.db_port
    },
    {
      name  = "DB_NAME"
      value = var.db_name
    },
    {
      name  = "DB_USER"
      value = var.db_user
    },
    {
      name  = "DB_PASSWORD"
      value = var.db_password
    },
    {
      name  = "SPRING_DATASOURCE_URL"
      value = "jdbc:mariadb://${var.db_host}:${var.db_port}/${var.db_name}?allowPublicKeyRetrieval=true"
    },
    {
      name  = "SPRING_JPA_DATABASE_PLATFORM"
      value = "org.hibernate.dialect.MySQL8Dialect"
    },
    {
      name  = "JAVA_TOOL_OPTIONS"
      value = var.java_tool_options
    }
  ]
}

resource "railway_service_domain" "backend_domain" {
  environment_id = railway_project.gestor_proyectos.default_environment.id
  service_id     = railway_service.backend.id
  subdomain      = "backend-production-gestor"
}

# -----------------------------------------------------------------------------
# Servicio 2: Microservicio Frontend Web (Ejercicio5Cliente)
# -----------------------------------------------------------------------------
resource "railway_service" "frontend" {
  name               = "frontend"
  project_id         = railway_project.gestor_proyectos.id
  source_repo        = var.github_repo
  source_repo_branch = var.github_branch
  root_directory     = "Ejercicio5Cliente"
}

resource "railway_variable_collection" "frontend_vars" {
  environment_id = railway_project.gestor_proyectos.default_environment.id
  service_id     = railway_service.frontend.id

  variables = [
    {
      name  = "GESTOR_API_URL"
      value = var.backend_public_url
    },
    {
      name  = "JAVA_TOOL_OPTIONS"
      value = var.java_tool_options
    }
  ]
}

resource "railway_service_domain" "frontend_domain" {
  environment_id = railway_project.gestor_proyectos.default_environment.id
  service_id     = railway_service.frontend.id
  subdomain      = "frontend-production-gestor"
}
