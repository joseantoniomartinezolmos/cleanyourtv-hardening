<#
.SYNOPSIS
    Verifica que el puerto VDA TCP/IP (5555) del Fire TV esta cerrado tras desactivar depuracion.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "_common.ps1")

$ctx = Get-ProjectEnv
$ftvIp = $ctx.Vars["FIRETV_IP"]
$portStr = $ctx.Vars["FIRETV_VDA_PORT"]
if ([string]::IsNullOrWhiteSpace($portStr)) { $portStr = "5555" }
$port = [int]$portStr

if ([string]::IsNullOrWhiteSpace($ftvIp)) {
    throw "Falta FIRETV_IP en .env"
}

$client = New-Object System.Net.Sockets.TcpClient
try {
    $iar = $client.BeginConnect($ftvIp, $port, $null, $null)
    $wait = $iar.AsyncWaitHandle.WaitOne(3000, $false)
    if ($wait -and $client.Connected) {
        $client.EndConnect($iar)
        Write-Host "[ABIERTO] El puerto VDA ${ftvIp}:${port} sigue respondiendo. Desactiva TCP/IP y Modo Desarrollador en el Fire TV." -ForegroundColor Red
        exit 1
    }
    Write-Host "[CERRADO] El puerto VDA ${ftvIp}:${port} no responde." -ForegroundColor Green
    exit 0
}
finally {
    $client.Close()
}
