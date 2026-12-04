variable "project_name" {
  description = "Nombre del proyecto en Railway Cloud"
  type        = string
  default     = "lavish-wonder"
}

variable "environment_name" {
  description = "Nombre del entorno de despliegue en Railway"
  type        = string
  default     = "production"
}

variable "github_repo" {
  description = "Repositorio GitHub fuente para los microservicios"
  type        = string
  default     = "mmildred/ejercicio-admin-proyectos"
}

variable "github_branch" {
  description = "Rama principal conectada al despliegue continuo"
  type        = string
  default     = "main"
}

variable "java_tool_options" {
  description = "Parametros de memoria JVM para contenedores Spring Boot"
  type        = string
  default     = "-Xmx350m -Xms128m"
}

variable "db_host" {
  description = "Host interno de MySQL en la red privada de Railway"
  type        = string
  default     = "mysql.railway.internal"
}

variable "db_port" {
  description = "Puerto de base de datos MySQL"
  type        = string
  default     = "3306"
}

variable "db_name" {
  description = "Nombre de la base de datos en Railway"
  type        = string
  default     = "railway"
}

variable "db_user" {
  description = "Usuario de base de datos"
  type        = string
  default     = "root"
}

variable "db_password" {
  description = "Contrasena de base de datos (inyectada via TF_VAR_db_password, nunca en Git)"
  type        = string
  sensitive   = true
}

variable "backend_public_url" {
  description = "URL publica del microservicio Backend en Railway"
  type        = string
  default     = "https://backend-production-08218ac4.up.railway.app"
}
