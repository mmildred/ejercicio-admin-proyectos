variable "environment" {
  description = "Nombre del entorno objetivo"
  type        = string
  default     = "production-railway"
}

variable "backend_host" {
  description = "Dominio publico del Backend en Railway"
  type        = string
  default     = "backend-production-08218ac4.up.railway.app"
}

variable "frontend_host" {
  description = "Dominio publico del Frontend en Railway"
  type        = string
  default     = "frontend-production-a27fe9cf.up.railway.app"
}

variable "scrape_interval" {
  description = "Intervalo de recoleccion de metricas Prometheus"
  type        = string
  default     = "15s"
}

variable "verify_live_health" {
  description = "Ejecuta verificacion HTTP en vivo de /actuator/health durante plan/apply"
  type        = bool
  default     = true
}
