<#
.SYNOPSIS
    Fase 3 (Rollback): Revierte en orden inverso todas las acciones registradas en backups\applied_actions.json.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "_common.ps1")

$ctx = Get-ProjectEnv
$logPath = Join-Path $ctx.ProfileDir "backups\applied_actions.json"

if (-not (Test-Path $logPath)) {
    Write-Host "No existe registro de cambios aplicados ('$logPath'). Nada que revertir en el Fire TV." -ForegroundColor Yellow
    Write-Host "Recuerda revisar tambien las reglas personalizadas de AdGuard Home si las anadiste manualmente." -ForegroundColor Gray
    exit 0
}

$actions = @(Get-Content -Path $logPath -Raw -Encoding UTF8 | ConvertFrom-Json)
if ($actions.Count -eq 0) {
    Write-Host "El registro de acciones esta vacio. Nada que revertir." -ForegroundColor Yellow
    exit 0
}

[array]::Reverse($actions)

Write-Host "=== COMANDOS DE RESTAURACION PREVISTOS ===" -ForegroundColor Cyan
foreach ($a in $actions) {
    Write-Host ("- Revertir '{0}': {1}" -f $a.description, $a.rollback_command) -ForegroundColor White
}

if (-not (Test-VegaSshBridge -EnvCtx $ctx)) {
    exit 1
}

$confirm = Read-Host "`nEscribe exactamente 'SI-RESTAURAR' para ejecutar la reversion"
if ($confirm -ne "SI-RESTAURAR") {
    Write-Host "Restauracion cancelada." -ForegroundColor Gray
    exit 0
}

foreach ($a in $actions) {
    if ([string]::IsNullOrWhiteSpace($a.rollback_command)) {
        Write-Host "[OMITIDO] Sin comando de reversion para: $($a.description)" -ForegroundColor Yellow
        continue
    }
    Write-Host "Revirtiendo: $($a.description)..." -ForegroundColor Cyan
    $res = Invoke-VdaShell -EnvCtx $ctx -ShellCommand $a.rollback_command -TimeoutSeconds 25
    Write-Host $res.Output
    if ($res.ExitCode -ne 0) {
        Write-Host "[AVISO] Fallo al revertir '$($a.description)' (ExitCode $($res.ExitCode))." -ForegroundColor Red
    }
}

$archivePath = Join-Path $ctx.ProfileDir ("backups\applied_actions_reverted_{0}.json" -f (Get-Date -Format "yyyyMMdd_HHmmss"))
Move-Item -Path $logPath -Destination $archivePath -Force
Write-Host "`n[OK] Reversion completada. Historial archivado en '$archivePath'." -ForegroundColor Green
exit 0
