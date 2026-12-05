Write-Host "Deteniendo Prometheus, Alertmanager y Grafana..."
Get-Process prometheus, alertmanager, grafana-server -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Write-Host "Servicios de observabilidad detenidos."
