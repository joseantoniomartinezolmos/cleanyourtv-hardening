<#
.SYNOPSIS
    Revierte los paquetes desactivados en Xiaomi Smart TV usando tools\restore.ps1 y .env.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "load-env.ps1")

$ctx = Get-XiaomiProfileEnv
$repoRoot = $ctx.RepoRoot
$tvIp = $ctx.Vars["XIAOMI_TV_IP"]
if ([string]::IsNullOrWhiteSpace($tvIp)) {
    throw "Falta XIAOMI_TV_IP en .env"
}

$restoreScript = Join-Path $PSScriptRoot "..\cleanyourtv-base\tools\restore.ps1"
$debloatList = Join-Path $PSScriptRoot "..\debloat_xiaomi.txt"

Write-Host "Se restauraran los paquetes listados en '$debloatList' sobre Xiaomi TV ($tvIp)." -ForegroundColor Yellow
$confirm = Read-Host "Escribe 'SI-RESTAURAR' para continuar"
if ($confirm -ne "SI-RESTAURAR") {
    Write-Host "Operacion cancelada." -ForegroundColor Gray
    exit 0
}

& $restoreScript -TvHost $tvIp $debloatList
exit $LASTEXITCODE
