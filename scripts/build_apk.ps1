<#
.SYNOPSIS
    Compila el APK release arm64 con las claves publicas inyectadas desde .env (ficha 2.20).

.DESCRIPTION
    Un build suelto (flutter build apk sin --dart-define) deja String.fromEnvironment vacio:
    la app abre pero "no tiene conexion a la nube" (login sin backend). Este script es la
    UNICA via de build para publicar: lee .env, aborta si falta una variable, nunca inyecta
    una clave privilegiada y comprueba que el APK no quedo firmado con la keystore debug.

    Runbook: docs/PUBLISH_APK.md (paso 3). Despues: scripts/upload_apk.ps1.

    Backend supabase -> inyecta SUPABASE_URL y SUPABASE_PUBLISHABLE_KEY.
    Backend firebase -> no inyecta nada por defecto (la config va en google-services.json);
                        usa -Define para variables extra del perfil.
    En Dart se leen con String.fromEnvironment('SUPABASE_URL') y similares.

.EXAMPLE
    ./scripts/build_apk.ps1 -Backend supabase
.EXAMPLE
    ./scripts/build_apk.ps1 -Backend firebase -Define MAPS_TILE_URL -DryRun
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][ValidateSet('firebase', 'supabase')][string]$Backend,
    # Nombres de variables de .env adicionales a inyectar como --dart-define.
    [string[]]$Define = @(),
    # Archivo de variables. En CI las variables ya vienen del entorno y .env puede no existir.
    [string]$EnvFile = '.env',
    # Carpeta de la app Flutter (donde esta pubspec.yaml).
    [string]$AppDir = '.',
    # Solo con excepcion declarada: no exigir android/key.properties (keystore release).
    [switch]$SinKeyProperties,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Write-Paso { param([string]$Texto) Write-Host "==> $Texto" -ForegroundColor Cyan }
function Write-Aviso { param([string]$Texto) Write-Host "    $Texto" -ForegroundColor Yellow }
function Stop-Con { param([string]$Motivo) throw "ABORTADO: $Motivo" }

# --- Cargar .env sin pisar variables ya definidas (CI manda sobre el archivo) ---
$valores = @{}
if (Test-Path -LiteralPath $EnvFile -PathType Leaf) {
    foreach ($linea in Get-Content -LiteralPath $EnvFile) {
        $t = $linea.Trim()
        if ($t -eq '' -or $t.StartsWith('#')) { continue }
        $i = $t.IndexOf('=')
        if ($i -lt 1) { continue }
        $valores[$t.Substring(0, $i).Trim()] = $t.Substring($i + 1).Trim().Trim('"').Trim("'")
    }
    Write-Paso "Variables leidas de $EnvFile"
}
else {
    Write-Aviso "No existe '$EnvFile': se usan solo las variables del entorno (CI)."
}

function Get-Valor {
    param([string]$Nombre)
    $v = [Environment]::GetEnvironmentVariable($Nombre)
    if ([string]::IsNullOrWhiteSpace($v) -and $valores.ContainsKey($Nombre)) { $v = $valores[$Nombre] }
    return $v
}

# --- Variables a inyectar ---
$nombres = @()
if ($Backend -eq 'supabase') { $nombres += @('SUPABASE_URL', 'SUPABASE_PUBLISHABLE_KEY') }
$nombres += $Define
$nombres = @($nombres | Select-Object -Unique)

$defines = @()
foreach ($n in $nombres) {
    if ($n -match '(?i)SERVICE_ROLE|SECRET|PASSWORD|TOKEN|PRIVATE') {
        Stop-Con "'$n' parece una credencial privilegiada. Nunca va en el APK (docs/SEGURIDAD.md). Solo claves publicas/publicables."
    }
    $v = Get-Valor $n
    if ([string]::IsNullOrWhiteSpace($v) -or $v -eq 'CAMBIAR_ESTO') {
        Stop-Con "falta '$n' en $EnvFile / entorno (o sigue en CAMBIAR_ESTO). Sin ella el APK abriria sin conexion a la nube (ficha 2.20)."
    }
    $defines += "--dart-define=$n=$v"
}

# --- Comprobaciones previas ---
$pubspec = Join-Path $AppDir 'pubspec.yaml'
if (-not (Test-Path -LiteralPath $pubspec -PathType Leaf)) { Stop-Con "no hay pubspec.yaml en '$AppDir'. Usa -AppDir." }
$versionLinea = Select-String -LiteralPath $pubspec -Pattern '^\s*version\s*:\s*(\S+)' | Select-Object -First 1
if ($null -eq $versionLinea) { Stop-Con 'pubspec.yaml no tiene "version: X.Y.Z+N".' }
$version = $versionLinea.Matches[0].Groups[1].Value
if ($version -notmatch '\+(\d+)$') { Stop-Con "la version '$version' no lleva +N (versionCode). Ejemplo: 1.2.0+7." }
Write-Paso "Version del pubspec: $version (versionCode $($Matches[1]))"

if (-not $SinKeyProperties) {
    $keyProps = Join-Path $AppDir 'android/key.properties'
    if (-not (Test-Path -LiteralPath $keyProps -PathType Leaf)) {
        Stop-Con "falta android/key.properties (keystore release). Sin ella el APK saldria firmado en debug y Play Protect lo marcara (ficha 2.9)."
    }
}

# --- Build ---
$argsFlutter = @('build', 'apk', '--release', '--target-platform', 'android-arm64') + $defines
$visible = @('build', 'apk', '--release', '--target-platform', 'android-arm64') + @($nombres | ForEach-Object { "--dart-define=$_=***" })
Write-Paso "flutter $($visible -join ' ')"
if ($DryRun) { Write-Aviso 'DryRun: no se compila.'; exit 0 }

Push-Location $AppDir
try {
    & flutter @argsFlutter
    if ($LASTEXITCODE -ne 0) { Stop-Con 'flutter build apk fallo. Lee el PRIMER error del log (regla 22), no el ultimo.' }
}
finally { Pop-Location }

$apk = Join-Path $AppDir 'build/app/outputs/flutter-apk/app-release.apk'
if (-not (Test-Path -LiteralPath $apk)) { Stop-Con "no se genero '$apk'." }

# --- Firma: no debe ser debug ---
$apksigner = Get-Command apksigner -ErrorAction SilentlyContinue
if ($null -eq $apksigner -and $env:ANDROID_HOME) {
    $apksigner = Get-ChildItem -Path (Join-Path $env:ANDROID_HOME 'build-tools') -Recurse -Filter 'apksigner.bat' -ErrorAction SilentlyContinue |
        Sort-Object FullName -Descending | Select-Object -First 1
}
if ($null -ne $apksigner) {
    $ruta = if ($apksigner -is [System.Management.Automation.ApplicationInfo]) { $apksigner.Source } else { $apksigner.FullName }
    $cert = & $ruta verify --print-certs $apk 2>&1 | Out-String
    if ($cert -match 'Android Debug') { Stop-Con 'el APK esta firmado con la keystore DEBUG (ficha 2.9). Configura la keystore release.' }
    Write-Paso 'Firma release verificada (no es Android Debug)'
}
else {
    Write-Aviso 'apksigner no encontrado: verifica a mano que la firma no diga CN=Android Debug (docs/PUBLISH_APK.md paso 3).'
}

$sha = (Get-FileHash -LiteralPath $apk -Algorithm SHA256).Hash.ToLowerInvariant()
Write-Host ''
Write-Host "APK: $apk" -ForegroundColor Green
Write-Host "Version: $version ?? SHA-256: $sha"
Write-Host 'Siguiente paso: ./scripts/upload_apk.ps1 (docs/PUBLISH_APK.md).'

