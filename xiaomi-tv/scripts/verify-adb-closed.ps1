<#
.SYNOPSIS
    Verifica que el puerto ADB (5555) de Xiaomi Smart TV esta cerrado usando .env.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "load-env.ps1")

$ctx = Get-XiaomiProfileEnv
$tvIp = $ctx.Vars["XIAOMI_TV_IP"]
$portStr = $ctx.Vars["XIAOMI_TV_PORT"]
if ([string]::IsNullOrWhiteSpace($portStr)) { $portStr = "5555" }
$port = [int]$portStr

if ([string]::IsNullOrWhiteSpace($tvIp)) {
    throw "Falta XIAOMI_TV_IP en .env"
}

$client = New-Object System.Net.Sockets.TcpClient
try {
    $iar = $client.BeginConnect($tvIp, $port, $null, $null)
    $wait = $iar.AsyncWaitHandle.WaitOne(3000, $false)
    if ($wait -and $client.Connected) {
        $client.EndConnect($iar)
        Write-Host "[ABIERTO] El puerto ADB ${tvIp}:${port} sigue accesible. Desactiva Depuracion USB/Red en el televisor." -ForegroundColor Red
        exit 1
    }
    Write-Host "[CERRADO] El puerto ADB ${tvIp}:${port} esta cerrado." -ForegroundColor Green
    exit 0
}
finally {
    $client.Close()
}
