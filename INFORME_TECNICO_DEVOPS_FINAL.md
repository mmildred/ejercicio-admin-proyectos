# Evaluación Final · Circuito DevOps con Infraestructura como Código (IaC)

**Asignatura:** Gestión del Proceso de Desarrollo de Software  
**Unidad III:** Proceso de liberación y monitoreo  
**Proyecto:** Sistema Gestor de Proyectos (`admin-proyectos`: Microservicios Backend + Frontend + MySQL)  
**Estudiante:** Mildred Mariana Banda  
**Repositorio GitHub:** https://github.com/mmildred/ejercicio-admin-proyectos  
**Entorno Cloud Producción (Railway):**
- **Frontend Web:** https://frontend-production-a27fe9cf.up.railway.app
- **Backend API REST:** https://backend-production-08218ac4.up.railway.app

**Fecha de elaboración y verificación:** 3 de diciembre de 2026  

---

## 1. Objetivo, Alcance y Justificación Tecnológica

### 1.1 Objetivo
Diseñar, implementar, validar y demostrar un **circuito DevOps completo de extremo a extremo** sobre la arquitectura de microservicios del Gestor de Proyectos (actualizada a **Java 21 LTS**), integrando control de versiones en GitHub, pipelines CI/CD automatizados, pruebas unitarias y de integración con **100% de cobertura en JaCoCo**, análisis estático de calidad y seguridad (**SAST/SCA/IaC** con Trivy, Semgrep y SonarScanner), **Infraestructura como Código (IaC)** mediante **Terraform** y **Ansible**, despliegue operativo en **Railway Cloud** (Frontend, Backend y MySQL), observabilidad con **Spring Boot Actuator, Micrometer, Prometheus, Alertmanager, Grafana y trazabilidad por Correlation ID**, y evaluación controlada del rendimiento mediante **k6**.

### 1.2 Alcance
- **Microservicio Backend (`Ejercicio5MyAPIGestor`):** API REST con Spring Boot 2.7.17 + Spring Data JPA + Java 21 + Actuator/Prometheus conectado a MySQL en Railway.
- **Microservicio Frontend (`Ejercicio5Cliente`):** Aplicación web MVC con Spring Boot 3.2.5 + Thymeleaf + Bootstrap 5.3 + Java 21 + Actuator/Prometheus consumiendo la API REST del Backend.
- **Base de Datos (`MySQL` / `MariaDB`):** Esquema relacional `usuario`, `proyectos`, `tareas`, `comentarios` y `asignaciones` con inicialización versionada (`dump-dbgestor-202406261453.sql`).
- **Automatización CI/CD + IaC + Observabilidad + Rendimiento:** Todo versionado en Git sin credenciales expuestas.

### 1.3 Tecnologías Seleccionadas y Justificación Técnica

| Capacidad DevOps | Herramienta Seleccionada | Justificación Técnica |
| :--- | :--- | :--- |
| **Control de Versiones y CI/CD** | Git, GitHub Actions (`.github/workflows/devops-pipeline.yml`) y Jenkins (`Jenkinsfile`, `jenkins/*`) | GitHub Actions ejecuta en la nube el ciclo completo en cada `push` con historial público y artefactos descargables; los `Jenkinsfile` multi-pipeline mantienen compatibilidad con el servidor Jenkins institucional (JDK 21 + Maven 3.9). |
| **Pruebas y Cobertura** | JUnit 5, Mockito, MockMvc, Maven Surefire 3.2.5 y JaCoCo 0.8.11 | Estándar nativo del ecosistema Java/Maven. Permite validar lógica de negocio e integración HTTP generando reportes XML/CSV/HTML auditables con exclusiones justificadas de POJOs y configuración. |
| **Calidad y Seguridad (SAST/SCA/IaC)** | Trivy v0.77.0, Semgrep (OWASP Top 10 / Java) y SonarScanner (`sonar-maven-plugin` 5.5.0.6356) | Combina análisis estático de código fuente (Semgrep/Sonar excluyendo `target/`), escaneo de vulnerabilidades en dependencias `pom.xml` (SCA), detección de secretos y auditoría de misconfigurations en `Dockerfile` y Terraform (Trivy). |
| **Infraestructura como Código (IaC)** | **Terraform v1.17.2** + **Ansible** | **Justificación de alcance complementario:** **Terraform** se utiliza para el *aprovisionamiento declarativo e idempotente de infraestructura* (recursos Cloud en Railway, red/volúmenes/contenedores de observabilidad y manifiestos declarativos con estado gestionado). **Ansible** se utiliza para la *gestión de configuración y verificación operativa post-despliegue* (smoke tests idempotentes sobre endpoints, verificación de cabeceras y generación de reportes). |
| **Despliegue Cloud y Contenedores** | Docker (multi-stage `eclipse-temurin:21-jre-alpine`, usuario no-root) + **Railway Cloud** | Railway ofrece despliegue continuo desde Dockerfile con TLS automático, gestión segura de secretos en plataforma, base de datos MySQL administrada y logs centralizados sin costo operativo excesivo. |
| **Monitoreo y Observabilidad** | Spring Boot Actuator + Micrometer + Prometheus + Alertmanager + Grafana + `CorrelationIdFilter` | Expone métricas JVM (CPU, Heap, GC, hilos), HTTP (latencia histograma p95, RPS, códigos 2xx/4xx/5xx) y HikariCP en `/actuator/prometheus`. Incluye reglas de alerta, tablero Grafana auto-provisionado y trazabilidad mediante `X-Correlation-Id` en encabezados y logs. |
| **Evaluación del Rendimiento** | **Grafana k6 v2.4.0** | Herramienta moderna en Go, ligera y versionable en JavaScript; soporta escenarios por etapas (`stages`), métricas personalizadas, percentiles (`p90`, `p95`), validación automática de umbrales (SLOs) y exportación a JSON. |

---

## 2. Arquitectura DevOps y Flujo Extremo a Extremo

```mermaid
flowchart LR
    DEV["Desarrollador\n(Git + JDK 21)"] -->|"git push (main)"| GH["GitHub Repository\nmmildred/ejercicio-admin-proyectos"]

    subgraph CI["CI/CD, Calidad y Seguridad (GitHub Actions + Jenkins)"]
        BUILD["Build Maven\nJDK 21"] --> TEST["Surefire + JaCoCo\n41 Tests | 100% Cobertura"]
        TEST --> SAST["SAST / SCA / IaC Scan\nTrivy + Semgrep + Sonar"]
        SAST --> IACVAL["Validación IaC\nTerraform fmt/validate + SQL"]
        IACVAL --> DKR["Build Docker\nJava 21 Alpine (non-root)"]
    end

    GH --> BUILD

    subgraph IAC["Infraestructura como Código (infra/)"]
        TF["Terraform\nRailway + Observability +\nConfig-as-Code"]
        ANS["Ansible\nSmoke Tests & Config Check"]
    end

    IACVAL --> TF

    subgraph CLOUD["Railway Cloud (Producción)"]
        FE["Frontend Web\nEjercicio5Cliente\nSpring Boot 3.2.5 / Java 21"]
        BE["Backend API REST\nEjercicio5MyAPIGestor\nSpring Boot 2.7.17 / Java 21"]
        DB[("MySQL 8\nRailway Managed DB")]
        FE -->|"HTTPS REST + X-Correlation-Id"| BE
        BE -->|"JDBC HikariCP\nmysql.railway.internal:3306"| DB
    end

    DKR -->|"railway up / Auto-deploy"| CLOUD
    TF -.->|"Aprovisionamiento & Manifiesto"| CLOUD
    ANS -.->|"Verificación /actuator/health"| CLOUD

    subgraph OBS["Monitoreo, Observabilidad y Rendimiento"]
        PROM["Prometheus\nScrape HTTPS /actuator/prometheus"]
        AM["Alertmanager\n5 Reglas de Alerta"]
        GRAF["Grafana\nDashboard Auto-provisionado"]
        K6["k6 Load Testing\n20 VUs | p95 | RPS | SLOs"]
        PROM --> AM
        PROM --> GRAF
    end

    FE -->|"/actuator/prometheus\nLogs + traceId"| PROM
    BE -->|"/actuator/prometheus\nLogs + traceId"| PROM
    K6 -->|"Carga controlada"| FE
    K6 -->|"Carga controlada"| BE
    GRAF -.->|"Retroalimentación y Mejora Continua"| DEV
```

### Explicación del Flujo
1. **Codificación y Versionado:** Todo cambio en microservicios, Dockerfiles, IaC, monitoreo o pruebas de carga se versiona en `main` sin incluir secretos (`.env` y `*.tfvars` excluidos en `.gitignore`).
2. **Integración Continua y Calidad (CI):** Cada `push` dispara compilación en **JDK 21**, ejecución de **41 pruebas automatizadas** con **100% de cobertura JaCoCo** en ambos microservicios, validación SQL, escaneo **SAST/SCA/Misconfig** (Semgrep + Trivy) y validación de módulos **Terraform**.
3. **Aprovisionamiento y Configuración (IaC):** Terraform gestiona de forma declarativa los recursos Cloud (`infra/terraform/railway`), el stack de observabilidad Docker (`infra/terraform/observability`) y la generación/verificación en vivo de configuración (`infra/terraform/config-as-code`). Ansible verifica operativamente la disponibilidad e integración post-despliegue.
4. **Despliegue Cloud:** Railway construye imágenes inmutables multi-stage con usuario no-root (`appuser`) y `HEALTHCHECK`, inyectando variables seguras de entorno y exponiendo TLS en ambos microservicios.
5. **Observabilidad y Retroalimentación:** Prometheus recolecta métricas reales `/actuator/prometheus` cada 15s, Alertmanager evalúa 5 reglas críticas/preventivas, Grafana visualiza CPU, memoria Heap, latencia p95, RPS, errores 5xx y HikariCP, mientras `CorrelationIdFilter` traza cada solicitud con `traceId`. Finalmente, **k6** ejecuta pruebas de carga controladas cuyos resultados retroalimentan mejoras de rendimiento.

---

## 3. Infraestructura como Código (IaC) y Configuración Segura

### 3.1 Estructura Versionada
- `infra/terraform/railway/` — Aprovisionamiento declarativo de proyecto, servicios `backend`/`frontend`, variables parametrizadas (`db_password` marcado como `sensitive = true`) y dominios en Railway (`terraform-community-providers/railway v0.5.2`).
- `infra/terraform/observability/` — Aprovisionamiento reproducible con `kreuzwerker/docker v3.0.2` y `hashicorp/local v2.5.3` de red aislada, volúmenes persistentes y contenedores de Prometheus, Alertmanager y Grafana.
- `infra/terraform/config-as-code/` — Módulo portable (`hashicorp/local` + `hashicorp/http`) que genera `monitoring/prometheus/prometheus.yml` y `monitoring/deployment-manifest.json` validando en tiempo real `/actuator/health` en Railway.
- `infra/ansible/` — Inventario (`inventory.ini`) y playbook (`playbooks/configure_and_verify.yml`) para verificación operativa idempotente.
- `.env.example` y `infra/terraform/railway/terraform.tfvars.example` — Plantillas sin credenciales reales.

### 3.2 Verificación Real Ejecutada con Terraform v1.17.2
Evidencia almacenada en `evidencias_entrega/unidad3/iac/`:
- `terraform fmt -recursive infra/terraform` → Formato estándar aplicado.
- `infra/terraform/railway`: `terraform init` (provider `railway v0.5.2`) + `terraform validate` → **`Success! The configuration is valid.`**
- `infra/terraform/observability`: `terraform init` (providers `docker v3.0.2`, `local v2.5.3`) + `terraform validate` → **`Success! The configuration is valid.`**
- `infra/terraform/config-as-code`: `terraform init` → `terraform plan` → **`terraform apply -auto-approve`**:
  ```text
  Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
  Outputs:
    backend_health_status    = 200
    frontend_health_status   = 200
    deployment_manifest_file = ".../monitoring/deployment-manifest.json"
    prometheus_config_file   = ".../monitoring/prometheus/prometheus.yml"
  ```

### 3.3 Instrucciones de Reproducción Segura
```powershell
# 1. Preparar variables locales (sin subir .env a Git)
Copy-Item .env.example .env

# 2. Compilar y ejecutar pruebas + cobertura JaCoCo (JDK 21)
.\mvnw.cmd clean test -pl Ejercicio5MyAPIGestor,Ejercicio5Cliente -B

# 3. Validar y aplicar IaC con Terraform
cd infra\terraform\config-as-code
terraform init && terraform validate && terraform plan && terraform apply -auto-approve

# 4. Levantar stack completo de observabilidad (con Docker Desktop activo)
cd ..\observability
terraform init && terraform apply -auto-approve
# Alternativa directa: docker compose -f docker-compose.monitoring.yml up -d

# 5. Ejecutar prueba de carga controlada k6
k6 run performance/k6/load-test.js
```

---

## 4. Despliegue Cloud (Railway) e Integración Operativa

El despliegue en producción en **Railway Cloud** (`lavish-wonder` / entorno `production`) integra los tres componentes en operación continua:

| Componente | Servicio Railway | URL / Endpoint | Estado Verificado |
| :--- | :--- | :--- | :--- |
| **Frontend Web** | `frontend` (`Ejercicio5Cliente`) | https://frontend-production-a27fe9cf.up.railway.app | **ONLINE — HTTP 200** (`UP`) |
| **Backend API REST** | `backend` (`Ejercicio5MyAPIGestor`) | https://backend-production-08218ac4.up.railway.app | **ONLINE — HTTP 200** (`UP`) |
| **Base de Datos** | `MySQL` (volumen `mysql-volume`) | `mysql.railway.internal:3306/railway` | **ONLINE — `SELECT 1 = 1` (`UP`)** |

### Verificación Real de Integración (3 de diciembre de 2026)
1. **Salud Backend + MySQL (`GET /actuator/health`):**
   ```json
   {"status":"UP","components":{"db":{"status":"UP","details":{"database":"MySQL","validationQuery":"SELECT 1","result":1}},"diskSpace":{"status":"UP"},"ping":{"status":"UP"}}}
   ```
2. **Salud Frontend (`GET /actuator/health`):** `HTTP 200 OK` con encabezado `x-correlation-id` generado automáticamente.
3. **Flujo Integrado Completo Frontend → Backend → MySQL (`POST /verificarLogin`):**
   - Respuesta: **`HTTP/1.1 200 OK`**, `Content-Type: application/json`, encabezado `x-correlation-id: 775be2e1-3b3c-4cab-9233-ab7d0165db95`, retornando los datos del usuario autenticado desde MySQL y redirigiendo a `/inicio`.
4. **Métricas Prometheus en Producción:** `GET /actuator/prometheus` responde `HTTP 200 OK` en ambos microservicios exponiendo métricas JVM, HTTP y HikariCP.

---

## 5. Resultados y Reportes Verificables

### 5.1 Pruebas Unitarias, Integración (Surefire) y Cobertura (JaCoCo)
Reportes exportados en `evidencias_entrega/unidad3/pruebas_cobertura/`:

| Microservicio | Pruebas (Surefire) | Fallos / Errores | Instrucciones JaCoCo | Ramas JaCoCo | Líneas JaCoCo | Métodos JaCoCo |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Backend (`Ejercicio5MyAPIGestor`)** | 17 | 0 / 0 | **100.00%** (416/416) | **100.00%** (42/42) | **100.00%** (132/132) | **100.00%** (33/33) |
| **Frontend (`Ejercicio5Cliente`)** | 24 | 0 / 0 | **100.00%** (607/607) | **100.00%** (16/16) | **100.00%** (120/120) | **100.00%** (31/31) |
| **TOTAL** | **41** | **0 / 0** | **100.00%** | **100.00%** | **100.00%** | **100.00%** |

**Exclusiones justificadas en `pom.xml` (`jacoco-maven-plugin`):**
- `**/modelo/**`, `**/model/**`, `**/entity/**`, `**/dto/**`: POJOs de transferencia/entidades sin lógica de negocio condicional.
- `**/config/**`: Filtros e infraestructura transversal de Spring (`CorrelationIdFilter`).
- `**/*Application.*`: Punto de entrada estándar `SpringApplication.run`.
- `<sonar.exclusions>**/target/**</sonar.exclusions>`: Excluye únicamente binarios compilados manteniendo el 100% del código fuente `src/` bajo análisis.

### 5.2 Análisis de Calidad y Seguridad (SAST / SCA / Misconfig — Trivy v0.77.0 + Semgrep)
Reportes originales en `evidencias_entrega/unidad3/seguridad/`:

| Escaneo / Objetivo | Hallazgos Iniciales | Remediación Aplicada | Resultado Final |
| :--- | :--- | :--- | :--- |
| **Secretos en Repositorio (Trivy `secret`)** | Contraseña de BD presente en `docker-compose.yml` y `application.properties` | Eliminada del código fuente; migrada a variables de entorno y `.env.example` | **0 Secretos detectados** |
| **Dockerfiles (Trivy `misconfig`)** | `DS-0002` (HIGH: ejecución como `root`) y `DS-0026` (LOW: sin `HEALTHCHECK`) en ambos Dockerfiles | Creación de usuario sin privilegios `appuser` (`USER appuser`) y sonda `HEALTHCHECK` sobre `/actuator/health` | **0 Misconfigurations** |
| **Módulos Terraform (Trivy `misconfig`)** | 0 hallazgos en los 3 módulos (`railway`, `observability`, `config-as-code`) | Validación continua integrada en GitHub Actions | **0 Misconfigurations** |
| **Dependencias Maven (Trivy `vuln` SCA)** | `Ejercicio5MyAPIGestor/pom.xml`: 122 CVEs transitivos (10 CRIT, 45 HIGH); `Ejercicio5Cliente/pom.xml`: 95 CVEs transitivos (15 CRIT, 34 HIGH) | **Clasificación y plan de mitigación:** Provienen de dependencias transitivas del parent `spring-boot-starter-parent` 2.7.17 (EOS) y 3.2.5 (principalmente `jackson-databind`, `tomcat-embed-core`, `spring-web`). No afectan la exposición de credenciales ni inyección SQL; se documenta como deuda técnica planificada migrar el Backend de `javax.persistence` a `jakarta.persistence` (Spring Boot 3.4+/3.5+) para eliminar los CVEs transitivos. | **Documentado y clasificado** |

### 5.3 Monitoreo, Observabilidad y Alertas
Evidencias en `monitoring/` y `evidencias_entrega/unidad3/observabilidad/`:
- **Métricas recolectadas (`/actuator/prometheus`):** CPU del proceso JVM (`process_cpu_usage`), memoria Heap usada/máxima (`jvm_memory_used_bytes`), hilos vivos (`jvm_threads_live_threads`), conexiones de base de datos (`hikaricp_connections_active`, `hikaricp_connections_idle`), throughput (`http_server_requests_seconds_count`) y latencia con histogramas para cálculo de `p95` (`http_server_requests_seconds_bucket`).
- **Logs estructurados y Trazabilidad (`CorrelationIdFilter`):** Evidencia real capturada desde Railway:
  ```text
  traceId=6f98bebe-b876-4d7d-85df-141fcd4a3a8f service=frontend method=POST uri=/verificarLogin status=200 durationMs=283
  traceId=484fe7fd-6302-4fa8-bbec-c25fd455d9bd service=backend method=POST uri=/getUsuarioLogin status=200 durationMs=97
  ```
- **Reglas de Alerta (`monitoring/prometheus/alert_rules.yml` + Alertmanager):**
  1. `ServiceDown` (`critical`): servicio inaccesible > 30s (`up == 0`).
  2. `HighErrorRate5xx` (`critical`): tasa de errores 5xx > 5% en 5m.
  3. `HighLatencyP95` (`warning`): percentil 95 de latencia HTTP > 2.0s por 2m.
  4. `HighJvmHeapMemoryUsage` (`warning`): memoria Heap > 85% por 2m.
  5. `HighCpuUsage` (`warning`): CPU JVM > 80% por 2m.
- **Dashboard Grafana (`monitoring/grafana/dashboards/admin-proyectos-observability.json`):** 8 paneles auto-provisionados listos al iniciar Grafana en `http://localhost:3000`.

### 5.4 Evaluación del Rendimiento (Prueba de Carga Controlada con k6)
Script versionado en `performance/k6/load-test.js`; reportes originales en `evidencias_entrega/unidad3/rendimiento/k6_summary.json` y `k6_console_output.txt`.

- **Escenario ejecutado (entorno propio autorizado Railway Cloud):** Ramp-up controlado en 4 etapas (`10s → 5 VUs`, `20s → 15 VUs`, `10s → 20 VUs`, `10s → 0 VUs`, duración total `59.3s`).
- **Resultados reales obtenidos:**

| Métrica de Rendimiento | Resultado Medido | Umbral Objetivo (SLO) | Estado |
| :--- | :---: | :---: | :---: |
| **Total de Peticiones HTTP** | 395 peticiones (79 iteraciones completas) | Carga controlada ≤ 20 VUs | Cumplido |
| **Throughput (Rendimiento)** | **6.66 req/s** | Sostenido en nube gratuita | Cumplido |
| **Tasa de Error HTTP Global (`http_req_failed`)** | **1.27%** (5 timeouts TCP / 390 OK) | `< 5.00%` | **PASS** |
| **Tasa de Error Login Integrado (`POST /verificarLogin`)** | **0.00%** (100% exitosos) | `< 5.00%` | **PASS** |
| **Aserciones Funcionales (`checks`)** | **98.73%** (780 OK / 10 FAIL) | `> 95.00%` | **PASS** |
| **Latencia Promedio (`avg`) / Mediana (`p50`)** | **788.58 ms** / **585.85 ms** | Referencia | Óptimo |
| **Latencia Percentil 90 (`p90`)** | **1,337.92 ms** | Referencia | Aceptable |
| **Latencia Percentil 95 (`p95`)** | **2,458.43 ms** | `< 2,500 ms` | **PASS** |
| **Latencia Login Integrado (`avg` / `p95`)** | **884.71 ms** / **1,873.24 ms** | `< 2,500 ms` | **PASS** |
| **Latencia API `/buscarProyectos` (`avg` / `p95`)** | **1,221.87 ms** / **3,060.08 ms** | Identificado para mejora | Cuello de botella |

**Análisis de Rendimiento:** Todos los umbrales (SLOs) definidos en k6 fueron aprobados (`ok: true`). El flujo crítico de autenticación extremo a extremo (Frontend → Backend → MySQL) operó con **0% de fallos** y `p95 = 1.87s`. Los 5 fallos TCP (1.27%) ocurrieron únicamente durante la saturación de sockets salientes en el ramp-up hacia 20 VUs sobre el plan gratuito de Railway. El endpoint `POST /buscarProyectos` presentó el mayor tiempo de respuesta (`p95 = 3.06s`) al retornar la tabla completa sin paginación ni caché, lo cual constituye la principal recomendación de optimización futura.

---

## 6. Bitácora de Incidencias

| ID | Problema | Evidencia | Diagnóstico | Corrección | Nueva Ejecución y Resultado |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **INC-01** | Error `HTTP 502 Bad Gateway` (`Application failed to respond`) al iniciar sesión (`POST /verificarLogin`), mientras que el registro (`/saveUsuario`) funcionaba correctamente. | Consola del navegador y `Invoke-RestMethod` devolviendo `502` en ~1.03s sin excepciones en logs de Spring Boot. | `GestorController.verificarUsuario` retornaba directamente `template.postForEntity(...)`, propagando encabezados *hop-by-hop* del Backend (`Transfer-Encoding: chunked`, `Connection`, `Server: railway-hikari`) hacia el proxy HTTP/2 de Railway, el cual rechazaba la respuesta malformada. | En `GestorController.java` (`verificarUsuario`, `verificarTarea`, `cambiosTareas`) se extrajo únicamente el cuerpo mediante `ResponseEntity.ok(response.getBody())`, y se agregaron timeouts (5s/15s) y manejo de error en `login.js`. | Re-despliegue en Railway (`9651e450`) y prueba con `curl` + 79 iteraciones k6: **`HTTP 200 OK`, 0% de errores en `/verificarLogin`**. |
| **INC-02** | Error SQL `create sequence hibernate_sequence` y reconexiones lentas de HikariCP ante `App Sleeping` de MySQL en Railway. | Logs del Backend mostrando `SQLSyntaxErrorException` en DDL y `Error 1053: Server shutdown in progress` en HikariPool-1. | Hibernate 5 intentaba sintaxis de secuencia MariaDB contra MySQL 8 y conservaba conexiones cerradas cuando Railway hibernaba el contenedor MySQL. | Se fijó `spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.MySQL8Dialect`, se creó la tabla `hibernate_sequence` en `railway-init.sql` y se configuró HikariCP (`initialization-fail-timeout=-1`, `keepalive-time=60000`, `max-lifetime=240000`, `connection-test-query=SELECT 1`). | Backend inicia limpio y `/actuator/health` reporta `db: UP (SELECT 1 = 1)`. |
| **INC-03** | Exposición de contraseña por defecto en configuración y 4 hallazgos de seguridad en Dockerfiles (`DS-0002` y `DS-0026`). | Reporte inicial de Trivy v0.77.0 (`trivy_report.json`) reportando 2 `HIGH` (root user) y 2 `LOW` (sin `HEALTHCHECK`) más contraseña en `docker-compose.yml` y `application.properties`. | Los contenedores corrían como `root` por defecto sin sonda de salud y las propiedades locales incluían una contraseña por defecto. | Se eliminaron todas las contraseñas del código, se creó `.env.example`, se endurecieron ambos `Dockerfile` con `USER appuser` y `HEALTHCHECK` sobre `/actuator/health`. | Nuevo escaneo Trivy (`trivy_post_remediation_misconfig.txt`): **0 Secretos y 0 Misconfigurations** en Dockerfiles y Terraform. |
| **INC-04** | Cobertura de ramas JaCoCo en Frontend al 93.75% (15/16) y bloqueo del provider `docker` de Terraform cuando Docker Desktop está detenido. | Reporte JaCoCo inicial faltando rama nula en `getProyecto()` y error `open //./pipe/docker_engine` en `terraform apply`. | Faltaba caso de prueba unitaria para respuesta nula en `/proyecto` y acoplamiento de la generación de archivos `prometheus.yml` al daemon Docker. | Se añadió el caso de prueba en `GestorControllerUnitTests.java` y se separó el módulo portable `infra/terraform/config-as-code` (sin dependencia de Docker) del módulo `infra/terraform/observability`. | JaCoCo alcanza **100.00% en instrucciones, ramas, líneas y métodos** en ambos microservicios y `terraform apply` ejecuta con **2 recursos creados y HTTP 200 live**. |

---

## 7. Conclusiones Técnicas, Limitaciones y Guía de Defensa Presencial

### 7.1 Conclusiones
1. Se implementó un **circuito DevOps completo, automatizado y verificable** que abarca desde el commit en Git hasta la operación en producción en la nube, con pruebas unitarias/integración al **100% de cobertura**, auditoría de seguridad SAST/SCA/IaC, aprovisionamiento declarativo con **Terraform**, verificación con **Ansible**, observabilidad en tiempo real con **Actuator/Prometheus/Grafana** y evaluación de rendimiento con **k6**.
2. La instrumentación de observabilidad (`CorrelationIdFilter` + Actuator) demostró su valor práctico al permitir auditar en segundos las latencias reales por endpoint y validar la resolución definitiva del error 502 en el inicio de sesión.

### 7.2 Limitaciones Identificadas
- **Plan gratuito de Railway (`App Sleeping`):** Tras periodos prolongados de inactividad, la primera petición puede tardar entre 4 y 10 segundos mientras el contenedor despierta.
- **Actualización de Spring Boot 2.7.17 en Backend:** La eliminación completa de los CVEs transitivos reportados por Trivy requiere migrar las anotaciones `javax.persistence` a `jakarta.persistence` (Spring Boot 3.4+/3.5+), lo cual queda planificado para la siguiente iteración sin afectar la estabilidad actual.
- **Stack local Prometheus/Grafana:** Requiere tener Docker Desktop iniciado en el equipo anfitrión para visualizar el dashboard web en `localhost:3000`; no obstante, los endpoints `/actuator/prometheus` y `/actuator/health` operan 24/7 directamente en Railway Cloud.

### 7.3 Guía Rápida para Demostración Presencial (Viernes 4 de diciembre de 2026)
1. **Mostrar Repositorio y CI/CD en vivo:** Abrir https://github.com/mmildred/ejercicio-admin-proyectos → pestaña **Actions** (pipeline `Circuito DevOps CI/CD + SAST + IaC`).
2. **Demostrar Aplicación Cloud Integrada:** Abrir https://frontend-production-a27fe9cf.up.railway.app/login, iniciar sesión y verificar el acceso a `/inicio`, así como `/actuator/health` y `/actuator/prometheus` en ambos servicios.
3. **Demostrar Pruebas y Cobertura 100%:** Ejecutar `.\mvnw.cmd test -pl Ejercicio5MyAPIGestor,Ejercicio5Cliente` y abrir `target/site/jacoco/index.html`.
4. **Demostrar IaC con Terraform:** Ejecutar en `infra/terraform/config-as-code`: `terraform plan` y `terraform apply -auto-approve` (y con Docker Desktop abierto, en `infra/terraform/observability`: `terraform apply -auto-approve` para abrir Grafana en `http://localhost:3000` y Prometheus en `http://localhost:9090`).
5. **Demostrar Seguridad SAST:** Ejecutar `trivy fs . --scanners secret,misconfig` (0 secretos, 0 misconfigurations).
6. **Demostrar Rendimiento:** Ejecutar `k6 run performance/k6/load-test.js` y mostrar los thresholds aprobados.
