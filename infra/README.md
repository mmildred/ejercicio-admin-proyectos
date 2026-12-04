# Infraestructura como Codigo (IaC) - Admin Proyectos

Este directorio concentra la automatizacion declarativa del aprovisionamiento y la configuracion del circuito DevOps, combinando **Terraform** y **Ansible** segun el alcance tecnico optimo de cada herramienta:

| Herramienta | Rol en la arquitectura | Alcance concreto |
| :--- | :--- | :--- |
| **Terraform** (`infra/terraform/railway`) | **Aprovisionamiento Cloud declarativo** | Define proyecto, entorno `production`, servicios `backend` y `frontend` conectados a GitHub, variables parametrizadas (sin secretos en Git) y dominios publicos en Railway Cloud. |
| **Terraform** (`infra/terraform/observability`) | **Aprovisionamiento de Observabilidad (Docker)** | Aprovisiona de forma reproducible la red aislada, volumenes persistentes, configuracion `prometheus.yml` y contenedores de Prometheus, Alertmanager y Grafana. |
| **Terraform** (`infra/terraform/config-as-code`) | **Configuracion declarativa y verificacion live** | Genera `monitoring/prometheus/prometheus.yml` y `monitoring/deployment-manifest.json`, validando por HTTP la salud (`/actuator/health`) de los servicios desplegados en Railway sin requerir daemon Docker local. |
| **Ansible** (`infra/ansible`) | **Gestion de configuracion y verificacion operativa** | Ejecuta pruebas de humo idempotentes sobre los endpoints Cloud (`/actuator/health`, `/actuator/prometheus`, `/login`, `/buscarUsuarios`, encabezado `X-Correlation-Id`) y exporta reporte JSON auditable. |

## Reproduccion segura (sin credenciales en Git)

```powershell
# 1. Validar formato y sintaxis de todos los modulos Terraform
terraform fmt -check -recursive infra/terraform

# 2. Aprovisionamiento declarativo Cloud (requiere RAILWAY_TOKEN y TF_VAR_db_password en entorno)
cd infra/terraform/railway
terraform init
terraform validate

# 3. Generacion declarativa de configuracion + verificacion en vivo contra Railway
cd ../config-as-code
terraform init
terraform plan
terraform apply -auto-approve

# 4. Aprovisionamiento completo del stack local Prometheus + Alertmanager + Grafana (con Docker activo)
cd ../observability
terraform init
terraform plan
terraform apply -auto-approve
```
