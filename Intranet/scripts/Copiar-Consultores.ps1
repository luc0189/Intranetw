# Copia al IIS el DLL que deja publicos los consultores de precios.
# Ejecutar en el servidor, en PowerShell como administrador.
$ErrorActionPreference = "Stop"
$clone = "C:\AppsFor\Intranet"
$dll = Join-Path $clone "Intranet\_deploy_consultores\Intranet.dll"
$siteDll = "C:\inetpub\wwwroot\publish_web\bin\Intranet.dll"

git -C $clone pull --ff-only origin nuevoequipo
if ($LASTEXITCODE -ne 0) { throw "git pull fallo." }
if (-not (Test-Path -LiteralPath $dll)) { throw "No se encontro $dll" }

Copy-Item -LiteralPath $dll -Destination $siteDll -Force
$appcmd = Join-Path $env:windir "system32\inetsrv\appcmd.exe"
& $appcmd recycle apppool /apppool.name:"intranet_"
Write-Host "Listo. DLL de consultores copiado."
