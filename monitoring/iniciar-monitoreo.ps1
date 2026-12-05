# =============================================================================
# Inicia Prometheus (:9090), Alertmanager (:9093) y Grafana (:3000) de forma
# nativa en Windows (sin depender de Docker Desktop) monitoreando Railway Cloud
# =============================================================================
$ErrorActionPreference = "Stop"

$toolsDir   = "C:\Users\marim\.monitoring-tools"
$projectDir = Split-Path -Parent $PSScriptRoot
$monDir     = $PSScriptRoot

$promExe  = Join-Path $toolsDir "prometheus-2.51.2.windows-amd64\prometheus.exe"
$amExe    = Join-Path $toolsDir "alertmanager-0.27.0.windows-amd64\alertmanager.exe"
$grafDir  = Join-Path $toolsDir "grafana-v10.4.2"
$grafExe  = Join-Path $grafDir  "bin\grafana-server.exe"

if (-not (Test-Path $promExe) -or -not (Test-Path $amExe) -or -not (Test-Path $grafExe)) {
    Write-Error "No se encontraron los binarios en $toolsDir. Verifica la instalacion."
    exit 1
}

# Detener instancias previas si existen
Get-Process prometheus, alertmanager, grafana-server -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 1

$dataDir = Join-Path $toolsDir "data"
New-Item -ItemType Directory -Force -Path "$dataDir\prometheus", "$dataDir\alertmanager", "$dataDir\grafana", "$dataDir\logs" | Out-Null

# 1. Iniciar Alertmanager (:9093)
Write-Host "Iniciando Alertmanager en http://localhost:9093 ..."
Start-Process -FilePath $amExe `
    -ArgumentList "--config.file=`"$monDir\alertmanager\alertmanager.yml`"", "--storage.path=`"$dataDir\alertmanager`"" `
    -WindowStyle Hidden

# 2. Iniciar Prometheus (:9090)
Write-Host "Iniciando Prometheus en http://localhost:9090 ..."
Start-Process -FilePath $promExe `
    -WorkingDirectory "$monDir\prometheus" `
    -ArgumentList "--config.file=`"$monDir\prometheus\prometheus-windows.yml`"", "--storage.tsdb.path=`"$dataDir\prometheus`"", "--web.enable-lifecycle" `
    -WindowStyle Hidden

# 3. Configurar e iniciar Grafana (:3000) con datasource y dashboard auto-provisionados
Write-Host "Iniciando Grafana en http://localhost:3000 ..."
$grafIni = Join-Path $dataDir "grafana-custom.ini"
@"
[paths]
data = $dataDir\grafana
logs = $dataDir\logs
provisioning = $monDir\grafana\provisioning-windows

[server]
http_port = 3000

[security]
admin_user = admin
admin_password = admin-devops-local

[auth.anonymous]
enabled = true
org_role = Viewer

[dashboards]
default_home_dashboard_path = $monDir\grafana\dashboards\admin-proyectos-observability.json
"@ | Set-Content -Path $grafIni -Encoding UTF8

Start-Process -FilePath $grafExe `
    -WorkingDirectory $grafDir `
    -ArgumentList "--homepath=`"$grafDir`"", "--config=`"$grafIni`"" `
    -WindowStyle Hidden

Write-Host ""
Write-Host "=================================================================="
Write-Host "  STACK DE OBSERVABILIDAD INICIADO CORRECTAMENTE"
Write-Host "=================================================================="
Write-Host "  Grafana (Dashboard) : http://localhost:3000/d/admin-proyectos-devops"
Write-Host "                        (acceso directo sin login o admin / admin-devops-local)"
Write-Host "  Prometheus Targets  : http://localhost:9090/targets"
Write-Host "  Prometheus Alertas  : http://localhost:9090/alerts"
Write-Host "  Alertmanager        : http://localhost:9093"
Write-Host "=================================================================="
