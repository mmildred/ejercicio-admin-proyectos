# Etapa de construccion (Multi-stage build) con Java 21 JDK
FROM eclipse-temurin:21-jdk-alpine AS builder
WORKDIR /app

# Copiar Maven desde imagen oficial para compilar en Alpine con Java 21
COPY --from=maven:3.9-eclipse-temurin-21-alpine /usr/share/maven /usr/share/maven
ENV MAVEN_HOME=/usr/share/maven
ENV PATH=$MAVEN_HOME/bin:$PATH

# Copiar archivos del proyecto
COPY pom.xml .
COPY src ./src

# Compilar y empaquetar el microservicio Frontend
RUN mvn clean package -DskipTests

# Etapa final de ejecucion con Java 21 JRE ligero y usuario no-root (DS-0002)
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# Crear usuario sin privilegios para ejecucion segura del contenedor
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Copiar artefacto .jar generado con permisos del usuario no-root
COPY --from=builder --chown=appuser:appgroup /app/target/*.jar app.jar

USER appuser

EXPOSE 8082

# Sonda de salud nativa sobre Spring Boot Actuator (DS-0026)
HEALTHCHECK --interval=30s --timeout=5s --start-period=25s --retries=3 \
  CMD wget -qO- http://127.0.0.1:${PORT:-8082}/actuator/health || exit 1

ENTRYPOINT ["sh", "-c", "java -Dserver.port=${PORT:-8082} -jar app.jar"]
