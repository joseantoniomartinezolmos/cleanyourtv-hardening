<#
.SYNOPSIS
    Fase 3 (Reversible): Aplica cambios aprobados desde un manifiesto JSON en Vega OS 2.1.
    Por defecto se ejecuta en modo simulacion (-DryRun). Para ejecutar realmente, pasa -Execute
    y confirma manualmente escribiendo 'SI-APLICAR'.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ManifestPath,
    [switch]$Execute
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "_common.ps1")

if (-not (Test-Path $ManifestPath)) {
    throw "No se encuentra el manifiesto '$ManifestPath'."
}

$ctx = Get-ProjectEnv
$manifest = Get-Content -Path $ManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json

if ($null -eq $manifest.actions -or $manifest.actions.Count -eq 0) {
    Write-Host "El manifiesto '$ManifestPath' no contiene acciones pendientes (lista vacia)." -ForegroundColor Yellow
    exit 0
}

Write-Host "=== PLAN DE CAMBIOS PROPUESTO ===" -ForegroundColor Cyan
$idx = 0
foreach ($act in $manifest.actions) {
    $idx++
    Write-Host ("[{0}] {1}" -f $idx, $act.description) -ForegroundColor White
    Write-Host ("    Comando VDA: {0}" -f $act.command) -ForegroundColor Gray
    Write-Host ("    Reversion:   {0}" -f $act.rollback_command) -ForegroundColor DarkGray
}

if (-not $Execute) {
    Write-Host "`n[MODO SIMULACION] No se ejecuto ningun comando. Pasa -Execute tras revisar para aplicar." -ForegroundColor Yellow
    exit 0
}

# Verificar que exista un backup previo antes de permitir escritura
$backupsDir = Join-Path $ctx.ProfileDir "backups"
$hasBackup = $false
if (Test-Path $backupsDir) {
    $dirs = Get-ChildItem -Path $backupsDir -Directory -ErrorAction SilentlyContinue
    if ($dirs.Count -gt 0) {
        $hasBackup = $true
    }
}
if (-not $hasBackup) {
    throw "No existe ningun backup previo en '$backupsDir'. Ejecuta primero '02_inspect_readonly.ps1'."
}

if (-not (Test-VegaSshBridge -EnvCtx $ctx)) {
    exit 1
}

Write-Host "`nATENCION: Vas a ejecutar $($manifest.actions.Count) comando(s) sobre el Fire TV." -ForegroundColor Red
$confirm = Read-Host "Escribe exactamente 'SI-APLICAR' para confirmar"
if ($confirm -ne "SI-APLICAR") {
    Write-Host "Ejecucion cancelada por el usuario." -ForegroundColor Gray
    exit 0
}

$logPath = Join-Path $backupsDir "applied_actions.json"
$history = @()
if (Test-Path $logPath) {
    $existing = Get-Content -Path $logPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($null -ne $existing) {
        $history = @($existing)
    }
}

foreach ($act in $manifest.actions) {
    Write-Host "Aplicando: $($act.description)..." -ForegroundColor Cyan
    $res = Invoke-VdaShell -EnvCtx $ctx -ShellCommand $act.command -TimeoutSeconds 25
    Write-Host $res.Output
    if ($res.ExitCode -ne 0) {
        Write-Host "[ERROR] El comando fallo con codigo $($res.ExitCode). Deteniendo ejecucion." -ForegroundColor Red
        exit $res.ExitCode
    }
    $history += [PSCustomObject]@{
        timestamp        = (Get-Date).ToString("o")
        description      = $act.description
        command          = $act.command
        rollback_command = $act.rollback_command
    }
}

$history | ConvertTo-Json -Depth 4 | Set-Content -Path $logPath -Encoding UTF8
Write-Host "`n[OK] Acciones aplicadas y registradas para reversion en '$logPath'." -ForegroundColor Green
exit 0
