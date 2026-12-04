# Portafolio de Evidencias · Gestión del Proceso de Desarrollo de Software

**Estudiante:** Mildred Mariana Banda  
**Proyecto:** Sistema Gestor de Proyectos (`admin-proyectos`)  
**Repositorio Oficial:** https://github.com/mmildred/ejercicio-admin-proyectos  
**Última actualización:** 3 de diciembre de 2026  

---

## Índice Trazable de Evidencias (Unidades I, II y III)

### Unidad I — Fundamentos, Control de Versiones y Actualización Tecnológica (Java 21 + Maven + Jenkins)
| Evidencia | Archivo en Repositorio | Descripción Técnica |
| :--- | :--- | :--- |
| Documento técnico de actualización | [`DOCUMENTO_TECNICO_ACTUALIZACION.md`](../DOCUMENTO_TECNICO_ACTUALIZACION.md) | Detalle completo de la migración a Java 21 LTS, Jenkins JDK 21 y Maven 3.9. |
| POMs originales (línea base) | [`evidencias_entrega/pom-original-Ejercicio5MyAPIGestor.xml`](pom-original-Ejercicio5MyAPIGestor.xml)<br>[`evidencias_entrega/pom-original-Ejercicio5Cliente.xml`](pom-original-Ejercicio5Cliente.xml) | Estado original de ambos microservicios antes del upgrade. |
| POMs actualizados (Java 21 + Plugins) | [`evidencias_entrega/pom-actualizado-Ejercicio5MyAPIGestor.xml`](pom-actualizado-Ejercicio5MyAPIGestor.xml)<br>[`evidencias_entrega/pom-actualizado-Ejercicio5Cliente.xml`](pom-actualizado-Ejercicio5Cliente.xml) | Integración de Java 21, `maven-surefire-plugin`, `jacoco-maven-plugin` y `sonar-maven-plugin`. |

### Unidad II — Contenerización, Pruebas Automatizadas (100% JaCoCo), Calidad y Pipelines CI/CD
| Evidencia | Archivo en Repositorio | Descripción Técnica |
| :--- | :--- | :--- |
| Dockerfiles Multi-stage Java 21 (endurecidos) | [`Ejercicio5MyAPIGestor/Dockerfile`](../Ejercicio5MyAPIGestor/Dockerfile)<br>[`Ejercicio5Cliente/Dockerfile`](../Ejercicio5Cliente/Dockerfile) | Imágenes `eclipse-temurin:21-jre-alpine`, usuario `appuser` (non-root) y `HEALTHCHECK`. |
| Orquestación Docker Compose | [`docker-compose.yml`](../docker-compose.yml)<br>[`.env.example`](../.env.example) | Stack completo (MariaDB + Backend + Frontend) parametrizado sin secretos hardcodeados. |
| Suites de pruebas unitarias e integración | [`Ejercicio5MyAPIGestor/src/test/.../GestorUnitTests.java`](../Ejercicio5MyAPIGestor/src/test/java/com/mx/cbtis/gestor/GestorUnitTests.java)<br>[`Ejercicio5Cliente/src/test/.../GestorControllerUnitTests.java`](../Ejercicio5Cliente/src/test/java/com/mx/cbtis/GestorControllerUnitTests.java)<br>[`Ejercicio5Cliente/src/test/.../ClienteIntegracionTests.java`](../Ejercicio5Cliente/src/test/java/com/mx/cbtis/ClienteIntegracionTests.java) | 41 pruebas automatizadas con JUnit 5, Mockito y MockMvc alcanzando 100% de cobertura. |
| Pipelines CI/CD (Jenkins + GitHub Actions) | [`Jenkinsfile`](../Jenkinsfile)<br>[`jenkins/backend/Jenkinsfile`](../jenkins/backend/Jenkinsfile)<br>[`jenkins/frontend/Jenkinsfile`](../jenkins/frontend/Jenkinsfile)<br>[`jenkins/database/Jenkinsfile`](../jenkins/database/Jenkinsfile)<br>[`.github/workflows/devops-pipeline.yml`](../.github/workflows/devops-pipeline.yml) | Pipelines multi-etapa con JDK 21, pruebas, JaCoCo, SonarQube, Semgrep, Trivy, Terraform y Docker. |

### Unidad III — Liberación Cloud, Infraestructura como Código (IaC), Observabilidad y Rendimiento
| Evidencia | Ubicación / Archivo | Resultado Verificado |
| :--- | :--- | :--- |
| **Informe Técnico Integrador Final** | [`INFORME_TECNICO_DEVOPS_FINAL.md`](../INFORME_TECNICO_DEVOPS_FINAL.md) | Arquitectura Mermaid, justificación IaC, resultados, bitácora de 4 incidencias y conclusiones. |
| **IaC — Terraform & Ansible** | [`infra/README.md`](../infra/README.md)<br>[`infra/terraform/railway/`](../infra/terraform/railway/)<br>[`infra/terraform/observability/`](../infra/terraform/observability/)<br>[`infra/terraform/config-as-code/`](../infra/terraform/config-as-code/)<br>[`infra/ansible/playbooks/configure_and_verify.yml`](../infra/ansible/playbooks/configure_and_verify.yml) | Evidencias de `init`, `validate`, `plan`, `apply` y `output` en [`evidencias_entrega/unidad3/iac/`](unidad3/iac/). |
| **Reportes Surefire + JaCoCo (100%)** | [`evidencias_entrega/unidad3/pruebas_cobertura/`](unidad3/pruebas_cobertura/) | Backend: 17 tests, 100% cobertura.<br>Frontend: 24 tests, 100% cobertura. |
| **Reportes SAST / SCA / Misconfig (Trivy)** | [`evidencias_entrega/unidad3/seguridad/trivy_report.txt`](unidad3/seguridad/trivy_report.txt)<br>[`evidencias_entrega/unidad3/seguridad/trivy_post_remediation_misconfig.txt`](unidad3/seguridad/trivy_post_remediation_misconfig.txt) | **0 secretos y 0 misconfigurations** tras remediación de Dockerfiles y eliminación de credenciales. |
| **Observabilidad (Actuator, Prometheus, Grafana, Alertas y Trazas)** | [`monitoring/`](../monitoring/)<br>[`docker-compose.monitoring.yml`](../docker-compose.monitoring.yml)<br>[`evidencias_entrega/unidad3/observabilidad/`](unidad3/observabilidad/) | Health `UP` (incluyendo MySQL `SELECT 1`), métricas `/actuator/prometheus`, 5 reglas de alerta, dashboard Grafana y logs con `traceId`. |
| **Evaluación del Rendimiento (k6)** | [`performance/k6/load-test.js`](../performance/k6/load-test.js)<br>[`evidencias_entrega/unidad3/rendimiento/k6_summary.json`](unidad3/rendimiento/k6_summary.json)<br>[`evidencias_entrega/unidad3/rendimiento/k6_console_output.txt`](unidad3/rendimiento/k6_console_output.txt) | 395 peticiones (6.66 req/s), 20 VUs, p95 = 2,458 ms, 0% errores en login, todos los SLOs en **PASS**. |
