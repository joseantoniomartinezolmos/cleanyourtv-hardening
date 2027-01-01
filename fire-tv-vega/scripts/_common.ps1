# ==============================================================================
# Utilidades compartidas para Fire TV Stick HD (Vega OS 2.1) - PowerShell 5.1
# ==============================================================================

function Get-ProjectEnv {
    $repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
    $envPath = Join-Path $repoRoot ".env"
    if (-not (Test-Path $envPath)) {
        throw "No se encontro '.env' en '$repoRoot'. Copia '.env.example' a '.env' y rellena tus datos."
    }

    $vars = @{}
    foreach ($rawLine in (Get-Content -Path $envPath -Encoding UTF8)) {
        $line = $rawLine.Trim()
        if ([string]::IsNullOrWhiteSpace($line) -or $line.StartsWith("#")) {
            continue
        }
        $idx = $line.IndexOf("=")
        if ($idx -le 0) {
            continue
        }
        $key = $line.Substring(0, $idx).Trim()
        $val = $line.Substring($idx + 1).Trim()
        $vars[$key] = $val
    }

    return @{
        RepoRoot   = $repoRoot
        ProfileDir = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
        Vars       = $vars
    }
}

function Invoke-BridgeSsh {
    param(
        [Parameter(Mandatory = $true)]
        [hashtable]$EnvCtx,
        [Parameter(Mandatory = $true)]
        [string]$RemoteCommand,
        [int]$TimeoutSeconds = 15
    )

    $user = $EnvCtx.Vars["VEGA_BRIDGE_USER"]
    $bridgeHost = $EnvCtx.Vars["VEGA_BRIDGE_HOST"]
    if ([string]::IsNullOrWhiteSpace($user) -or [string]::IsNullOrWhiteSpace($bridgeHost)) {
        throw "Faltan VEGA_BRIDGE_USER o VEGA_BRIDGE_HOST en .env"
    }

    $target = "${user}@${bridgeHost}"
    $oldEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $rawOut = & ssh -o BatchMode=yes -o "ConnectTimeout=$TimeoutSeconds" $target $RemoteCommand 2>&1
        $exitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $oldEap
    }

    $lines = @()
    foreach ($item in $rawOut) {
        $lines += $item.ToString()
    }

    return @{
        ExitCode = $exitCode
        Output   = ($lines -join "`n")
    }
}

function Test-VegaSshBridge {
    param(
        [Parameter(Mandatory = $true)]
        [hashtable]$EnvCtx
    )

    $res = Invoke-BridgeSsh -EnvCtx $EnvCtx -RemoteCommand "echo SSH_BRIDGE_OK" -TimeoutSeconds 8
    if ($res.ExitCode -eq 0 -and $res.Output -match "SSH_BRIDGE_OK") {
        return $true
    }

    $user = $EnvCtx.Vars["VEGA_BRIDGE_USER"]
    $bridgeHost = $EnvCtx.Vars["VEGA_BRIDGE_HOST"]

    Write-Host "[ERROR] No se pudo autenticar por SSH sin contraseña hacia ${user}@${bridgeHost}." -ForegroundColor Red
    if (-not [string]::IsNullOrWhiteSpace($res.Output)) {
        Write-Host "Detalle SSH: $($res.Output)" -ForegroundColor DarkYellow
    }
    Write-Host ""
    Write-Host "Activa UNA de estas dos opciones para habilitar el puente:" -ForegroundColor Yellow
    Write-Host "  Opcion A (en Arch Linux): sudo tailscale set --ssh" -ForegroundColor Cyan
    Write-Host "  Opcion B (en Windows):    ssh-keygen -t ed25519 y añadir ~/.ssh/id_ed25519.pub a ~/.ssh/authorized_keys en Arch Linux" -ForegroundColor Cyan
    return $false
}

function Invoke-VegaCmd {
    param(
        [Parameter(Mandatory = $true)]
        [hashtable]$EnvCtx,
        [Parameter(Mandatory = $true)]
        [string]$SubCommand,
        [int]$TimeoutSeconds = 20
    )

    $vegaBin = $EnvCtx.Vars["VEGA_BIN"]
    if ([string]::IsNullOrWhiteSpace($vegaBin)) {
        $user = $EnvCtx.Vars["VEGA_BRIDGE_USER"]
        $vegaBin = "/home/$user/vega/bin/vega"
    }

    $remoteCmd = "unset TMPDIR; $vegaBin $SubCommand"
    return (Invoke-BridgeSsh -EnvCtx $EnvCtx -RemoteCommand $remoteCmd -TimeoutSeconds $TimeoutSeconds)
}

function Invoke-VdaShell {
    param(
        [Parameter(Mandatory = $true)]
        [hashtable]$EnvCtx,
        [Parameter(Mandatory = $true)]
        [string]$ShellCommand,
        [int]$TimeoutSeconds = 20
    )

    $ftvIp = $EnvCtx.Vars["FIRETV_IP"]
    $ftvPort = $EnvCtx.Vars["FIRETV_VDA_PORT"]
    if ([string]::IsNullOrWhiteSpace($ftvPort)) { $ftvPort = "5555" }

    # Escapa comillas simples para pasar el comando seguro a sh -c dentro de vda shell
    $escaped = $ShellCommand.Replace("'", "'\''")
    $subCmd = "exec vda -s ${ftvIp}:${ftvPort} shell '$escaped'"
    return (Invoke-VegaCmd -EnvCtx $EnvCtx -SubCommand $subCmd -TimeoutSeconds $TimeoutSeconds)
}

function New-VegaBackupDir {
    param(
        [Parameter(Mandatory = $true)]
        [hashtable]$EnvCtx
    )

    $baseDir = Join-Path $EnvCtx.ProfileDir "backups"
    if (-not (Test-Path $baseDir)) {
        New-Item -ItemType Directory -Path $baseDir -Force | Out-Null
    }
    $stamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $runDir = Join-Path $baseDir $stamp
    New-Item -ItemType Directory -Path $runDir -Force | Out-Null
    return $runDir
}
