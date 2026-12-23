# Publicacion incremental para el servidor remoto.
# Compara el proyecto con publish_web y genera un ZIP solo con lo que cambio.
#
# Uso:
#   powershell -ExecutionPolicy Bypass -File .\scripts\Publicar-Rapido.ps1
#   powershell -ExecutionPolicy Bypass -File .\scripts\Publicar-Rapido.ps1 -IncluirWebConfig
#   powershell -ExecutionPolicy Bypass -File .\scripts\Publicar-Rapido.ps1 -DestinoRemoto "\\servidor\c$\inetpub\wwwroot\publish_web"

[CmdletBinding()]
param(
    [string]$DestinoRemoto = "",
    [switch]$IncluirWebConfig,
    [switch]$SinCompilar,
    [switch]$NoActualizarReferencia,
    [switch]$CompararHash
)

$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$configPath = Join-Path $PSScriptRoot "publicar-rapido.json"
$config = Get-Content -LiteralPath $configPath -Raw | ConvertFrom-Json

if (-not $DestinoRemoto) {
    $DestinoRemoto = [string]$config.destinoRemoto
}

$referencia = Join-Path $projectRoot ([string]$config.referenciaPublicada)
$salidaDelta = Join-Path $projectRoot ([string]$config.salidaDelta)
$configuration = [string]$config.configuracion
$platform = [string]$config.plataforma
$excludeWebConfig = [bool]$config.excluirWebConfig
if ($IncluirWebConfig) {
    $excludeWebConfig = $false
}

function Get-MsBuildPath {
    $candidates = @(
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Professional\MSBuild\Current\Bin\MSBuild.exe",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Enterprise\MSBuild\Current\Bin\MSBuild.exe",
        "${env:ProgramFiles}\Microsoft Visual Studio\18\Community\MSBuild\Current\Bin\MSBuild.exe",
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2019\Community\MSBuild\Current\Bin\MSBuild.exe",
        "$env:windir\Microsoft.NET\Framework\v4.0.30319\MSBuild.exe"
    )

    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate)) {
            return $candidate
        }
    }

    throw "No se encontro MSBuild. Abra el proyecto con Visual Studio o instale Build Tools."
}

function Test-ExcludedPath {
    param([string]$RelativePath)

    $normalized = $RelativePath -replace "/", "\"
    $excludedRoots = @(
        "publish_web\",
        "publish_delta\",
        "obj\",
        "packages\",
        ".git\",
        ".vs\",
        ".cursor\",
        ".specify\",
        "specs\",
        "scripts\",
        "node_modules\",
        "bower_components\",
        "App_Data\",
        "text\"
    )

    foreach ($root in $excludedRoots) {
        if ($normalized.StartsWith($root, [System.StringComparison]::OrdinalIgnoreCase)) {
            return $true
        }
    }

    if ($normalized.StartsWith("bin\", [System.StringComparison]::OrdinalIgnoreCase)) {
        $binExtension = [IO.Path]::GetExtension($normalized).ToLowerInvariant()
        return $binExtension -eq ".pdb"
    }

    $extension = [IO.Path]::GetExtension($normalized).ToLowerInvariant()
    $allowedExtensions = @(
        ".aspx", ".ascx", ".master", ".asax", ".ashx", ".asmx", ".svc",
        ".rdlc", ".rdl", ".css", ".js", ".html", ".htm",
        ".png", ".jpg", ".jpeg", ".gif", ".svg", ".webp", ".ico", ".bmp",
        ".woff", ".woff2", ".ttf", ".eot",
        ".dll", ".config"
    )
    if ($allowedExtensions -notcontains $extension) {
        return $true
    }

    $fileName = [IO.Path]::GetFileName($normalized)
    if ($fileName -ieq "packages.config") {
        return $true
    }
    if ($excludeWebConfig -and ($fileName -ieq "Web.config" -or $fileName -ieq "Web.Debug.config" -or $fileName -ieq "Web.Release.config")) {
        return $true
    }

    return $false
}

function Get-FileSha256 {
    param([string]$Path)
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
}

function Test-FileChanged {
    param(
        [string]$SourcePath,
        [string]$PublishedPath
    )

    if (-not [IO.File]::Exists($PublishedPath)) {
        return $true
    }

    $sourceInfo = New-Object IO.FileInfo $SourcePath
    $publishedInfo = New-Object IO.FileInfo $PublishedPath
    if ($sourceInfo.Length -ne $publishedInfo.Length) {
        return $true
    }

    if (-not $script:CompararHash) {
        return $false
    }

    return (Get-FileSha256 $SourcePath) -ne (Get-FileSha256 $PublishedPath)
}

function Add-ChangedFile {
    param(
        [System.Collections.Generic.List[string]]$Changed,
        [string]$RelativePath
    )

    if (-not $Changed.Contains($RelativePath)) {
        $Changed.Add($RelativePath)
    }
}

if (-not (Test-Path -LiteralPath $referencia)) {
    throw "No existe la carpeta de referencia $referencia. Publique una vez el sitio completo antes de usar la publicacion rapida."
}

if (-not $SinCompilar) {
    $msbuild = Get-MsBuildPath
    $csproj = Join-Path $projectRoot "Intranet.csproj"
    Write-Host "Compilando $configuration|$platform ..."
    & $msbuild $csproj /t:Build /p:Configuration=$configuration /p:Platform=$platform /v:minimal /nologo
    if ($LASTEXITCODE -ne 0) {
        throw "La compilacion fallo con codigo $LASTEXITCODE"
    }
}

$dllPath = Join-Path $projectRoot "bin\Intranet.dll"
if (-not (Test-Path -LiteralPath $dllPath)) {
    throw "No se encontro bin\Intranet.dll. Compile el proyecto antes de publicar."
}

Write-Host "Buscando archivos cambiados respecto a $referencia ..."

$changed = New-Object System.Collections.Generic.List[string]
$publishedFiles = [System.IO.Directory]::EnumerateFiles($referencia, "*", [System.IO.SearchOption]::AllDirectories)
$checked = 0
foreach ($publishedPath in $publishedFiles) {
    $relative = $publishedPath.Substring($referencia.Length).TrimStart("\", "/")
    if (Test-ExcludedPath -RelativePath $relative) {
        continue
    }

    $sourcePath = Join-Path $projectRoot $relative
    if (-not [IO.File]::Exists($sourcePath)) {
        continue
    }

    if (Test-FileChanged -SourcePath $sourcePath -PublishedPath $publishedPath) {
        Add-ChangedFile -Changed $changed -RelativePath $relative
    }

    $checked++
    if (($checked % 500) -eq 0) {
        Write-Host "  revisados: $checked"
    }
}

$newFileRoots = @("Vista", "dist", "plugins", "SqlServerTypes")
foreach ($rootName in $newFileRoots) {
    $rootPath = Join-Path $projectRoot $rootName
    if (-not (Test-Path -LiteralPath $rootPath)) {
        continue
    }

    foreach ($sourcePath in [System.IO.Directory]::EnumerateFiles($rootPath, "*", [System.IO.SearchOption]::AllDirectories)) {
        $relative = $sourcePath.Substring($projectRoot.Length).TrimStart("\", "/")
        if (Test-ExcludedPath -RelativePath $relative) {
            continue
        }

        $publishedPath = Join-Path $referencia $relative
        if (Test-Path -LiteralPath $publishedPath) {
            continue
        }

        $publishedDir = Split-Path -Parent $publishedPath
        $extension = [IO.Path]::GetExtension($relative).ToLowerInvariant()
        $isPage = @(".aspx", ".ascx", ".master", ".ashx", ".rdlc", ".rdl") -contains $extension
        if ($isPage -or (Test-Path -LiteralPath $publishedDir)) {
            Add-ChangedFile -Changed $changed -RelativePath $relative
        }
    }
}

Get-ChildItem -LiteralPath $projectRoot -File | ForEach-Object {
    $relative = $_.Name
    if (Test-ExcludedPath -RelativePath $relative) {
        return
    }
    $publishedPath = Join-Path $referencia $relative
    if (-not (Test-Path -LiteralPath $publishedPath)) {
        Add-ChangedFile -Changed $changed -RelativePath $relative
    }
}

$binRoot = Join-Path $projectRoot "bin"
if (Test-Path -LiteralPath $binRoot) {
    foreach ($sourcePath in [System.IO.Directory]::EnumerateFiles($binRoot, "*", [System.IO.SearchOption]::AllDirectories)) {
        $relative = $sourcePath.Substring($projectRoot.Length).TrimStart("\", "/")
        if (Test-ExcludedPath -RelativePath $relative) {
            continue
        }
        $publishedPath = Join-Path $referencia $relative
        if (Test-FileChanged -SourcePath $sourcePath -PublishedPath $publishedPath) {
            Add-ChangedFile -Changed $changed -RelativePath $relative
        }
    }
}

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$stage = Join-Path $salidaDelta "intranet-delta-$stamp"
$filesStage = Join-Path $stage "archivos"
$zipPath = Join-Path $salidaDelta "intranet-delta-$stamp.zip"
$latestZip = Join-Path $salidaDelta "intranet-delta-ultimo.zip"

if (Test-Path -LiteralPath $salidaDelta) {
    Get-ChildItem -LiteralPath $salidaDelta -Force | Remove-Item -Recurse -Force
}
New-Item -ItemType Directory -Path $filesStage -Force | Out-Null

if ($changed.Count -eq 0) {
    Write-Host "No hay cambios respecto a publish_web. No se genero paquete."
    exit 0
}

foreach ($relative in $changed) {
    $source = Join-Path $projectRoot $relative
    $target = Join-Path $filesStage $relative
    $targetDir = Split-Path -Parent $target
    if (-not (Test-Path -LiteralPath $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    }
    Copy-Item -LiteralPath $source -Destination $target -Force
}

$changed | Set-Content -LiteralPath (Join-Path $stage "lista-archivos.txt") -Encoding UTF8
Copy-Item -LiteralPath (Join-Path $PSScriptRoot "Aplicar-Delta.ps1") -Destination (Join-Path $stage "Aplicar-Delta.ps1") -Force

if (Test-Path -LiteralPath $zipPath) {
    Remove-Item -LiteralPath $zipPath -Force
}
Compress-Archive -Path (Join-Path $stage "*") -DestinationPath $zipPath -Force
Copy-Item -LiteralPath $zipPath -Destination $latestZip -Force
Copy-Item -LiteralPath (Join-Path $PSScriptRoot "Aplicar-Delta.ps1") -Destination (Join-Path $salidaDelta "Aplicar-Delta.ps1") -Force

if (-not $NoActualizarReferencia) {
    foreach ($relative in $changed) {
        $source = Join-Path $projectRoot $relative
        $target = Join-Path $referencia $relative
        $targetDir = Split-Path -Parent $target
        if (-not (Test-Path -LiteralPath $targetDir)) {
            New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
        }
        Copy-Item -LiteralPath $source -Destination $target -Force
    }
}

Write-Host ""
Write-Host "Paquete incremental listo."
Write-Host "Archivos cambiados: $($changed.Count)"
$changed | ForEach-Object { Write-Host "  $_" }
Write-Host "ZIP: $zipPath"
Write-Host "Copia rapida: $latestZip"
Write-Host ("Tamano ZIP: {0:N1} KB" -f ((Get-Item -LiteralPath $zipPath).Length / 1KB))

if ($DestinoRemoto) {
    if (-not (Test-Path -LiteralPath $DestinoRemoto)) {
        throw "El destino remoto no esta accesible: $DestinoRemoto"
    }

    Write-Host "Copiando archivos al destino remoto $DestinoRemoto ..."
    foreach ($relative in $changed) {
        $source = Join-Path $filesStage $relative
        $target = Join-Path $DestinoRemoto $relative
        $targetDir = Split-Path -Parent $target
        if (-not (Test-Path -LiteralPath $targetDir)) {
            New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
        }
        Copy-Item -LiteralPath $source -Destination $target -Force
        Write-Host "  remoto: $relative"
    }
    Write-Host "Copia remota terminada. Recicle el grupo de aplicaciones intranet_ si IIS no toma el cambio."
}
else {
    Write-Host ""
    Write-Host "Siguiente paso en el servidor:"
    Write-Host "1. Copie intranet-delta-ultimo.zip al servidor."
    Write-Host "2. Ejecute:"
    Write-Host "   powershell -ExecutionPolicy Bypass -File .\Aplicar-Delta.ps1 -Zip C:\Temp\intranet-delta-ultimo.zip -Sitio `"$($config.rutaSitioServidor)`""
}
