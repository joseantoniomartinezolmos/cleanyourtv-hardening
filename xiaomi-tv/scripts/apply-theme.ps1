<#
.SYNOPSIS
    Aplica el tema Rick Liquid Glass al perfil aislado de Xiaomi Smart TV leyendo XIAOMI_TV_IP desde .env.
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

$themeScript = Join-Path $PSScriptRoot "..\cleanyourtv-base\tools\theme.ps1"
$themeDir = Join-Path $PSScriptRoot "..\theme"

Write-Host "Aplicando tema Rick Liquid Glass a Xiaomi TV ($tvIp)..." -ForegroundColor Cyan
& $themeScript -TvHost $tvIp $themeDir
exit $LASTEXITCODE
