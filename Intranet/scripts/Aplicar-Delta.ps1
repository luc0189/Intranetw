# Aplica en el servidor IIS un paquete incremental generado por Publicar-Rapido.ps1.
# Uso en el servidor:
#   powershell -ExecutionPolicy Bypass -File .\Aplicar-Delta.ps1 -Zip C:\Temp\intranet-delta.zip

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Zip,

    [string]$Sitio = "C:\inetpub\wwwroot\publish_web",

    [string]$AppPool = "intranet_"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $Zip)) {
    throw "No se encontro el paquete: $Zip"
}

if (-not (Test-Path -LiteralPath $Sitio)) {
    throw "No se encontro la carpeta del sitio: $Sitio"
}

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$work = Join-Path $env:TEMP "intranet-delta-$stamp"
$backup = Join-Path $Sitio "_backup_delta\$stamp"

New-Item -ItemType Directory -Path $work -Force | Out-Null
New-Item -ItemType Directory -Path $backup -Force | Out-Null

Write-Host "Extrayendo $Zip ..."
Expand-Archive -LiteralPath $Zip -DestinationPath $work -Force

$filesRoot = Join-Path $work "archivos"
if (-not (Test-Path -LiteralPath $filesRoot)) {
    $filesRoot = $work
}

$copied = 0
Get-ChildItem -LiteralPath $filesRoot -Recurse -File | ForEach-Object {
    $relative = $_.FullName.Substring($filesRoot.Length).TrimStart("\", "/")
    if ($relative -match '^(lista-archivos\.txt|Aplicar-Delta\.ps1)$') {
        return
    }

    $target = Join-Path $Sitio $relative
    $targetDir = Split-Path -Parent $target
    if (-not (Test-Path -LiteralPath $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    }

    if (Test-Path -LiteralPath $target) {
        $backupTarget = Join-Path $backup $relative
        $backupDir = Split-Path -Parent $backupTarget
        if (-not (Test-Path -LiteralPath $backupDir)) {
            New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
        }
        Copy-Item -LiteralPath $target -Destination $backupTarget -Force
    }

    Copy-Item -LiteralPath $_.FullName -Destination $target -Force
    $copied++
    Write-Host "  actualizado: $relative"
}

$appcmd = Join-Path $env:windir "system32\inetsrv\appcmd.exe"
if ((Test-Path -LiteralPath $appcmd) -and $AppPool) {
    Write-Host "Reciclando el grupo de aplicaciones $AppPool ..."
    & $appcmd recycle apppool /apppool.name:"$AppPool" | Out-Host
}

Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "Listo. Archivos aplicados: $copied"
Write-Host "Copia de respaldo: $backup"
Write-Host "Si algo falla, restaure esa carpeta sobre $Sitio"
