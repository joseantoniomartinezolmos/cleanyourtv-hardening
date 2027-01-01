<#
.SYNOPSIS
    Fase 2 (Solo lectura): Inspecciona permisos, herramientas, paquetes, procesos y red en Vega OS 2.1,
    guardando un volcado completo en profiles\fire-tv-vega\backups\<timestamp>\.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "_common.ps1")

$ctx = Get-ProjectEnv
if (-not (Test-VegaSshBridge -EnvCtx $ctx)) {
    exit 1
}

$ftvIp = $ctx.Vars["FIRETV_IP"]
$ftvPort = $ctx.Vars["FIRETV_VDA_PORT"]
if ([string]::IsNullOrWhiteSpace($ftvPort)) { $ftvPort = "5555" }

$backupDir = New-VegaBackupDir -EnvCtx $ctx
Write-Host "Guardando auditoria de solo lectura en: $backupDir" -ForegroundColor Cyan

# 00: Estado de dispositivos Vega / VDA
$rConn = Invoke-VegaCmd -EnvCtx $ctx -SubCommand "exec vda connect ${ftvIp}:${ftvPort}"
$rDevList = Invoke-VegaCmd -EnvCtx $ctx -SubCommand "device list"
$rVdaDevs = Invoke-VegaCmd -EnvCtx $ctx -SubCommand "exec vda devices"
$content00 = @(
    "=== vda connect ===", $rConn.Output,
    "=== vega device list ===", $rDevList.Output,
    "=== vda devices ===", $rVdaDevs.Output
) -join "`n"
Set-Content -Path (Join-Path $backupDir "00_vega_devices.txt") -Value $content00 -Encoding UTF8

$probes = @(
    @{ File = "01_system_info.txt";      Cmd = "id; echo '--- UNAME ---'; uname -a; echo '--- OS-RELEASE ---'; cat /etc/os-release 2>/dev/null; echo '--- UPTIME ---'; uptime; echo '--- FREE ---'; free -m; echo '--- DF ---'; df -h" },
    @{ File = "02_available_tools.txt";  Cmd = "which vpm vlcm vdcm systemctl pm service ace 2>&1; echo '--- USR_BIN ---'; ls /usr/bin 2>/dev/null; echo '--- BIN ---'; ls /bin 2>/dev/null" },
    @{ File = "03_vpm_inventory.txt";    Cmd = "vpm list packages 2>&1; echo '--- VPM LIST APPS ---'; vpm list apps --category=com.amazon.category.main 2>&1; echo '--- VPM CATEGORIES ---'; vpm list categories 2>&1; echo '--- VPM DEFAULT LAUNCHER ---'; vpm get default com.amazon.category.launcher 2>&1; echo '--- VPM STATUS ---'; vpm status 2>&1" },
    @{ File = "04_vlcm_inventory.txt";   Cmd = "vlcm --help 2>&1; echo '--- VLCM LIST ---'; vlcm list 2>&1" },
    @{ File = "05_vdcm_settings.txt";    Cmd = "vdcm --help 2>&1; echo '--- VDCM LIST ---'; vdcm list 2>&1" },
    @{ File = "06_network_dns.txt";      Cmd = "cat /etc/resolv.conf 2>&1; echo '--- IP ADDR ---'; ip addr 2>&1; echo '--- IP ROUTE ---'; ip route 2>&1; echo '--- WIFI_CLI ---'; ace mw wifi_cli get_net_state 2>&1" },
    @{ File = "07_processes_mounts.txt"; Cmd = "ps 2>&1; echo '--- MOUNT ---'; mount 2>&1" }
)

foreach ($p in $probes) {
    Write-Host "Ejecutando lectura: $($p.File)..." -ForegroundColor Gray
    $res = Invoke-VdaShell -EnvCtx $ctx -ShellCommand $p.Cmd -TimeoutSeconds 25
    $header = "# ExitCode: $($res.ExitCode)`n# Command: $($p.Cmd)`n`n"
    Set-Content -Path (Join-Path $backupDir $p.File) -Value ($header + $res.Output) -Encoding UTF8
}

Write-Host "`n[OK] Auditoria de solo lectura completada en '$backupDir'." -ForegroundColor Green
Write-Host "Revisa los archivos generados antes de preparar ningun manifiesto para Fase 3." -ForegroundColor Yellow
exit 0
