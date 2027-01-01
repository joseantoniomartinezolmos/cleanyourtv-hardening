# Carga las variables del archivo .env ubicado en la raíz del repositorio
function Get-XiaomiProfileEnv {
    $repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
    $envPath = Join-Path $repoRoot ".env"
    if (-not (Test-Path $envPath)) {
        throw "No se encontro el archivo '.env' en '$repoRoot'. Copia '.env.example' a '.env' y rellena tus valores."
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
        RepoRoot = $repoRoot
        Vars     = $vars
    }
}
