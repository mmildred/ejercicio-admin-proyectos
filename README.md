# Admin Proyectos · Circuito DevOps Completo con IaC, Cloud y Observabilidad

Sistema web de gestión de proyectos basado en microservicios **Java 21 LTS** (Spring Boot Backend REST API + Spring Boot Thymeleaf Frontend + MySQL), implementado con un circuito DevOps integral que abarca **CI/CD, 100% de cobertura en JaCoCo, SAST/SCA, Infraestructura como Código (Terraform + Ansible), Despliegue Cloud en Railway, Monitoreo (Prometheus + Alertmanager + Grafana + Correlation ID) y Pruebas de Rendimiento (k6)**.

## Entorno Cloud en Producción (Railway)
- **Frontend Web:** https://frontend-production-a27fe9cf.up.railway.app
- **Backend API REST:** https://backend-production-08218ac4.up.railway.app
- **Salud Backend:** https://backend-production-08218ac4.up.railway.app/actuator/health
- **Salud Frontend:** https://frontend-production-a27fe9cf.up.railway.app/actuator/health
- **Métricas Prometheus:** `/actuator/prometheus` (disponible en ambos servicios)

## Documentación y Evidencias
- **Informe Técnico Final (Unidad III):** [`INFORME_TECNICO_DEVOPS_FINAL.md`](INFORME_TECNICO_DEVOPS_FINAL.md)
- **Índice del Portafolio de Evidencias (Unidades I, II y III):** [`evidencias_entrega/PORTAFOLIO_EVIDENCIAS.md`](evidencias_entrega/PORTAFOLIO_EVIDENCIAS.md)
- **Guía de Infraestructura como Código (Terraform + Ansible):** [`infra/README.md`](infra/README.md)

## Comandos Rápidos de Verificación
```powershell
# 1. Pruebas automatizadas (Surefire) y cobertura 100% (JaCoCo) con JDK 21
.\mvnw.cmd clean test -pl Ejercicio5MyAPIGestor,Ejercicio5Cliente -B

# 2. Infraestructura como Código (Terraform)
cd infra\terraform\config-as-code
terraform init && terraform validate && terraform apply -auto-approve

# 3. Escaneo de seguridad SAST / Secretos / Misconfigurations (Trivy)
trivy fs . --scanners secret,misconfig

# 4. Prueba de carga controlada (k6)
k6 run performance/k6/load-test.js

# 5. Stack de monitoreo local (Prometheus + Alertmanager + Grafana)
docker compose -f docker-compose.monitoring.yml up -d
```
