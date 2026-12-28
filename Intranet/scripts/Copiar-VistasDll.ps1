# Copia al IIS el DLL y las vistas de cumpleanos y PermisosApp.
# Ejecutar en el servidor, en PowerShell como administrador.
$ErrorActionPreference = "Stop"
$clone = "C:\AppsFor\Intranet"
$pack = Join-Path $clone "Intranet\_deploy_vistas"
$site = "C:\inetpub\wwwroot\publish_web"

git -C $clone pull --ff-only origin nuevoequipo
if ($LASTEXITCODE -ne 0) { throw "git pull fallo." }

Copy-Item (Join-Path $pack "Intranet.dll") (Join-Path $site "bin\Intranet.dll") -Force
Copy-Item (Join-Path $pack "cumpleañeros.aspx") (Join-Path $site "Vista\cumpleañeros.aspx") -Force
Copy-Item (Join-Path $pack "PermisosApp.aspx") (Join-Path $site "Vista\Sistema\PermisosApp.aspx") -Force
Copy-Item (Join-Path $clone "Intranet\Vista\cumpleañeros.aspx") (Join-Path $site "Vista\cumpleañeros.aspx") -Force
Copy-Item (Join-Path $clone "Intranet\Vista\Sistema\PermisosApp.aspx") (Join-Path $site "Vista\Sistema\PermisosApp.aspx") -Force

$appcmd = Join-Path $env:windir "system32\inetsrv\appcmd.exe"
& $appcmd recycle apppool /apppool.name:"intranet_"
Write-Host "Listo. DLL y vistas copiados."
