variable "environment" {
  description = "Entorno monitoreado (cloud-railway | local)"
  type        = string
  default     = "cloud-railway"
}

variable "backend_host" {
  description = "Host del microservicio Backend en Railway (sin esquema https://)"
  type        = string
  default     = "backend-production-08218ac4.up.railway.app"
}

variable "frontend_host" {
  description = "Host del microservicio Frontend en Railway (sin esquema https://)"
  type        = string
  default     = "frontend-production-a27fe9cf.up.railway.app"
}

variable "scrape_interval" {
  description = "Intervalo de recoleccion de metricas de Prometheus"
  type        = string
  default     = "15s"
}

variable "prometheus_port" {
  description = "Puerto local expuesto para Prometheus"
  type        = number
  default     = 9090
}

variable "alertmanager_port" {
  description = "Puerto local expuesto para Alertmanager"
  type        = number
  default     = 9093
}

variable "grafana_port" {
  description = "Puerto local expuesto para Grafana"
  type        = number
  default     = 3000
}

variable "grafana_admin_user" {
  description = "Usuario administrador de Grafana"
  type        = string
  default     = "admin"
}

variable "grafana_admin_password" {
  description = "Contrasena de Grafana (inyectar via TF_VAR_grafana_admin_password)"
  type        = string
  sensitive   = true
  default     = "admin-devops-local"
}

variable "deploy_containers" {
  description = "Habilita el aprovisionamiento de contenedores Docker locales para Prometheus, Alertmanager y Grafana"
  type        = bool
  default     = true
}
