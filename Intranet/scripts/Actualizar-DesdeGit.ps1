# En el servidor: baja el repositorio y actualiza la carpeta de IIS.
# No clona encima del sitio publicado. El clon vive aparte y luego se copian
# solo los archivos de ejecucion.
#
# Uso:
#   powershell -ExecutionPolicy Bypass -File .\scripts\Actualizar-DesdeGit.ps1
#   powershell -ExecutionPolicy Bypass -File .\scripts\Actualizar-DesdeGit.ps1 -Forzar

[CmdletBinding()]
param(
    [switch]$Forzar,
    [switch]$IncluirWebConfig
)

$ErrorActionPreference = "Stop"

function Get-DeployConfig {
    $configPath = Join-Path $PSScriptRoot "git-deploy.json"
    if (-not (Test-Path -LiteralPath $configPath)) {
        throw "No se encontro $configPath"
    }
    return Get-Content -LiteralPath $configPath -Raw | ConvertFrom-Json
}

function Get-MsBuildPath {
    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (Test-Path -LiteralPath $vswhere) {
        $found = & $vswhere -latest -products * -requires Microsoft.Component.MSBuild -find "MSBuild\**\Bin\MSBuild.exe" | Select-Object -First 1
        if ($found -and (Test-Path -LiteralPath $found)) {
            return $found
        }
    }

    $candidates = @(
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2022\BuildTools\MSBuild\Current\Bin\MSBuild.exe",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\BuildTools\MSBuild\Current\Bin\MSBuild.exe",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Professional\MSBuild\Current\Bin\MSBuild.exe",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Enterprise\MSBuild\Current\Bin\MSBuild.exe",
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2019\BuildTools\MSBuild\Current\Bin\MSBuild.exe",
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2019\Community\MSBuild\Current\Bin\MSBuild.exe"
    )
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate)) {
            return $candidate
        }
    }
    throw "No se encontro MSBuild de Visual Studio. Instale Build Tools con .NET Framework 4.8 y las herramientas de compilacion web."
}

function Get-NuGetPath {
    $candidates = @(
        (Join-Path $PSScriptRoot "nuget.exe"),
        "${env:ProgramFiles(x86)}\NuGet\nuget.exe",
        "$env:LOCALAPPDATA\Microsoft\Windows\PowerShell\NuGet.exe"
    )
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate)) {
            return $candidate
        }
    }
    return $null
}

function Test-RuntimeFile {
    param(
        [string]$RelativePath,
        [bool]$ExcludeWebConfig
    )

    $normalized = $RelativePath -replace "/", "\"
    $blockedRoots = @(
        "publish_web\", "publish_delta\", "obj\", "packages\", ".git\", ".vs\",
        ".cursor\", ".specify\", "specs\", "scripts\", "node_modules\",
        "bower_components\", "App_Data\", "text\", "_backup_delta\"
    )
    foreach ($root in $blockedRoots) {
        if ($normalized.StartsWith($root, [System.StringComparison]::OrdinalIgnoreCase)) {
            return $false
        }
    }

    $fileName = [IO.Path]::GetFileName($normalized)
    if ($fileName -ieq "packages.config") {
        return $false
    }
    if ($ExcludeWebConfig -and ($fileName -ieq "Web.config" -or $fileName -ieq "Web.Debug.config" -or $fileName -ieq "Web.Release.config")) {
        return $false
    }

    if ($normalized.StartsWith("bin\", [System.StringComparison]::OrdinalIgnoreCase)) {
        return ([IO.Path]::GetExtension($normalized).ToLowerInvariant() -ne ".pdb")
    }

    $allowed = @(
        ".aspx", ".ascx", ".master", ".asax", ".ashx", ".asmx", ".svc",
        ".rdlc", ".rdl", ".css", ".js", ".html", ".htm",
        ".png", ".jpg", ".jpeg", ".gif", ".svg", ".webp", ".ico", ".bmp",
        ".woff", ".woff2", ".ttf", ".eot", ".dll", ".config"
    )
    return $allowed -contains ([IO.Path]::GetExtension($normalized).ToLowerInvariant())
}

function Test-FileChanged {
    param([string]$SourcePath, [string]$TargetPath)
    if (-not [IO.File]::Exists($TargetPath)) {
        return $true
    }
    $sourceInfo = New-Object IO.FileInfo $SourcePath
    $targetInfo = New-Object IO.FileInfo $TargetPath
    return $sourceInfo.Length -ne $targetInfo.Length
}

$config = Get-DeployConfig
$excludeWebConfig = [bool]$config.excluirWebConfig
if ($IncluirWebConfig) {
    $excludeWebConfig = $false
}

$clonePath = [string]$config.carpetaClon
$projectPath = Join-Path $clonePath ([string]$config.proyectoRelativo)
$sitePath = [string]$config.rutaSitioServidor
$branch = [string]$config.rama
$repoUrl = [string]$config.repoUrl
$statePath = Join-Path $clonePath ".git-deploy-state"

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "Git no esta instalado en el servidor."
}

if (-not (Test-Path -LiteralPath (Join-Path $clonePath ".git"))) {
    Write-Host "Clonando $repoUrl en $clonePath ..."
    $parent = Split-Path -Parent $clonePath
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    git clone --branch $branch --single-branch $repoUrl $clonePath
    if ($LASTEXITCODE -ne 0) {
        throw "No se pudo clonar el repositorio."
    }
}

Write-Host "Actualizando $branch desde origin ..."
git -C $clonePath fetch origin $branch
if ($LASTEXITCODE -ne 0) {
    throw "git fetch fallo."
}

$local = (git -C $clonePath rev-parse HEAD).Trim()
$remote = (git -C $clonePath rev-parse "origin/$branch").Trim()

if (-not $Forzar -and $local -eq $remote -and (Test-Path -LiteralPath $statePath)) {
    $lastDeployed = (Get-Content -LiteralPath $statePath -Raw).Trim()
    if ($lastDeployed -eq $local) {
        Write-Host "No hay commits nuevos. El sitio ya esta al dia."
        exit 0
    }
}

git -C $clonePath checkout $branch
git -C $clonePath pull --ff-only origin $branch
if ($LASTEXITCODE -ne 0) {
    throw "git pull fallo. Revise si hay cambios locales en el clon del servidor."
}

$current = (git -C $clonePath rev-parse HEAD).Trim()
Write-Host "Commit actual: $current"

$msbuild = Get-MsBuildPath
$nuget = Get-NuGetPath
$packagesDir = Join-Path $clonePath "packages"
if (-not (Test-Path -LiteralPath $packagesDir)) {
    if (-not $nuget) {
        throw "Falta la carpeta packages y no se encontro nuget.exe. Copie nuget.exe a scripts\ o restaure los paquetes en el servidor."
    }
    Write-Host "Restaurando paquetes NuGet ..."
    & $nuget restore (Join-Path $projectPath "Intranet.csproj") -PackagesDirectory $packagesDir
    if ($LASTEXITCODE -ne 0) {
        throw "nuget restore fallo."
    }
}

Write-Host "Compilando $($config.configuracion)|$($config.plataforma) ..."
& $msbuild (Join-Path $projectPath "Intranet.csproj") /t:Build /p:Configuration=$($config.configuracion) /p:Platform=$($config.plataforma) /v:minimal /nologo
if ($LASTEXITCODE -ne 0) {
    throw "La compilacion fallo."
}

if (-not (Test-Path -LiteralPath $sitePath)) {
    throw "No existe la carpeta del sitio IIS: $sitePath"
}

$copied = 0
$roots = @("", "Vista", "dist", "plugins", "SqlServerTypes", "New", "bin")
foreach ($rootName in $roots) {
    $scanRoot = if ($rootName) { Join-Path $projectPath $rootName } else { $projectPath }
    if (-not (Test-Path -LiteralPath $scanRoot)) {
        continue
    }

    $files = if ($rootName) {
        [IO.Directory]::EnumerateFiles($scanRoot, "*", [IO.SearchOption]::AllDirectories)
    }
    else {
        [IO.Directory]::EnumerateFiles($scanRoot, "*", [IO.SearchOption]::TopDirectoryOnly)
    }

    foreach ($sourcePath in $files) {
        $relative = $sourcePath.Substring($projectPath.Length).TrimStart("\", "/")
        if (-not (Test-RuntimeFile -RelativePath $relative -ExcludeWebConfig $excludeWebConfig)) {
            continue
        }

        $targetPath = Join-Path $sitePath $relative
        if (-not (Test-FileChanged -SourcePath $sourcePath -TargetPath $targetPath)) {
            continue
        }

        $targetDir = Split-Path -Parent $targetPath
        if (-not (Test-Path -LiteralPath $targetDir)) {
            New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
        }
        Copy-Item -LiteralPath $sourcePath -Destination $targetPath -Force
        $copied++
        Write-Host "  actualizado: $relative"
    }
}

$appcmd = Join-Path $env:windir "system32\inetsrv\appcmd.exe"
if ((Test-Path -LiteralPath $appcmd) -and $config.appPool) {
    Write-Host "Reciclando el grupo $($config.appPool) ..."
    & $appcmd recycle apppool /apppool.name:"$($config.appPool)" | Out-Host
}

Set-Content -LiteralPath $statePath -Value $current -Encoding ASCII
Write-Host ""
Write-Host "Despliegue terminado. Archivos copiados: $copied"
