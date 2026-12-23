# Primera instalacion en el servidor IIS.
# Crea el clon, deja lista la actualizacion y programa una tarea para bajar
# commits nuevos cada pocos minutos.
#
# Ejecutar PowerShell como administrador en el servidor:
#   powershell -ExecutionPolicy Bypass -File .\scripts\Instalar-ActualizacionGit.ps1

[CmdletBinding()]
param(
    [switch]$SinTarea
)

$ErrorActionPreference = "Stop"
$configPath = Join-Path $PSScriptRoot "git-deploy.json"
$config = Get-Content -LiteralPath $configPath -Raw | ConvertFrom-Json

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "Instale Git for Windows en el servidor antes de continuar."
}

$clonePath = [string]$config.carpetaClon
if (-not (Test-Path -LiteralPath (Join-Path $clonePath ".git"))) {
    Write-Host "Clonando $($config.repoUrl) ..."
    $parent = Split-Path -Parent $clonePath
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    git clone --branch $config.rama --single-branch $config.repoUrl $clonePath
    if ($LASTEXITCODE -ne 0) {
        throw "No se pudo clonar el repositorio. Si es privado, configure las credenciales de GitHub en el servidor."
    }
}
else {
    Write-Host "El clon ya existe en $clonePath"
}

$deployScript = Join-Path $clonePath "Intranet\scripts\Actualizar-DesdeGit.ps1"
if (-not (Test-Path -LiteralPath $deployScript)) {
    $deployScript = Join-Path $PSScriptRoot "Actualizar-DesdeGit.ps1"
}

Write-Host "Ejecutando la primera actualizacion ..."
& powershell -NoProfile -ExecutionPolicy Bypass -File $deployScript -Forzar
if ($LASTEXITCODE -ne 0) {
    throw "La primera actualizacion fallo."
}

if (-not $SinTarea) {
    $taskName = "IntranetGitDeploy"
    $interval = [int]$config.intervaloMinutos
    $action = "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$deployScript`""
    schtasks /Create /F /TN $taskName /SC MINUTE /MO $interval /RL HIGHEST /TR $action | Out-Host
    Write-Host "Tarea $taskName creada. Cada $interval minutos el servidor revisa GitHub y actualiza IIS."
}

Write-Host "Instalacion lista."
