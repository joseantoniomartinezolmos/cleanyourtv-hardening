<#
.SYNOPSIS
    Fase 2 (Solo lectura): Verifica puente SSH -> Arch Linux -> Vega CLI -> Fire TV VDA TCP/IP.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "_common.ps1")

$ctx = Get-ProjectEnv
$ftvIp = $ctx.Vars["FIRETV_IP"]
$ftvPort = $ctx.Vars["FIRETV_VDA_PORT"]
if ([string]::IsNullOrWhiteSpace($ftvPort)) { $ftvPort = "5555" }

Write-Host "=== 1. Verificando puente SSH/Tailscale ===" -ForegroundColor Cyan
if (-not (Test-VegaSshBridge -EnvCtx $ctx)) {
    exit 1
}
Write-Host "[OK] Puente SSH operativo." -ForegroundColor Green

Write-Host "`n=== 2. Version de Vega CLI ===" -ForegroundColor Cyan
$ver = Invoke-VegaCmd -EnvCtx $ctx -SubCommand "--version"
Write-Host $ver.Output

Write-Host "`n=== 3. Vega Device List ===" -ForegroundColor Cyan
$devList = Invoke-VegaCmd -EnvCtx $ctx -SubCommand "device list"
Write-Host $devList.Output

Write-Host "`n=== 4. Conexion VDA TCP/IP (${ftvIp}:${ftvPort}) ===" -ForegroundColor Cyan
$conn = Invoke-VegaCmd -EnvCtx $ctx -SubCommand "exec vda connect ${ftvIp}:${ftvPort}"
Write-Host $conn.Output

Write-Host "`n=== 5. VDA Devices ===" -ForegroundColor Cyan
$vdaDevs = Invoke-VegaCmd -EnvCtx $ctx -SubCommand "exec vda devices"
Write-Host $vdaDevs.Output

if ($vdaDevs.ExitCode -ne 0) {
    exit $vdaDevs.ExitCode
}
exit 0
