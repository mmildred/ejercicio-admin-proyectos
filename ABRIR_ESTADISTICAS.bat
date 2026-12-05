@echo off
title Observabilidad DevOps - Prometheus, Alertmanager y Grafana
echo ==================================================================
echo   Iniciando Prometheus (:9090), Alertmanager (:9093) y Grafana (:3000)...
echo ==================================================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0monitoring\iniciar-monitoreo.ps1"
timeout /t 5 /nobreak >nul
start "" "http://localhost:3000/d/admin-proyectos-devops"
echo.
echo Listo! Ya se abrio Grafana en tu navegador.
echo Puedes cerrar esta ventana; los servicios quedan corriendo en segundo plano.
pause
