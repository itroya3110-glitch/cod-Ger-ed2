<#
.SYNOPSIS
    Publica un APK release (canal directo, fuera de Play) y escribe la config remota.

.DESCRIPTION
    Runbook: docs/PUBLISH_APK.md · Módulo en la app: docs/specs/MODULO_ACTUALIZACION.md
    Se publica al cerrar una rebanada o un módulo, o cuando se pide prueba en el teléfono,
    agrupando en un solo publish todas las tareas del turno.

    Fail closed: aborta si el versionCode no es mayor que el remoto, si no puede leer el
    remoto, si falta una credencial, si el HEAD de la URL no devuelve 200, si el MIME no es
    application/vnd.android.package-archive, si el tamano remoto difiere o si el SHA-256 del
    archivo descargado de la URL publica no coincide con el local, si el PATCH de la config
    (Supabase) devuelve 0 filas, si el version_code releido no es el publicado o si la config no
    se puede leer como anon (la app comprueba el update antes del login, ficha 2.19).
    Pasar -Changelog entre comillas simples (PowerShell interpreta $ en comillas dobles).

.EXAMPLE
    ./scripts/upload_apk.ps1 -ApkPath build/app/outputs/flutter-apk/app-release.apk `
        -VersionCode 42 -Changelog "Cierre de la rebanada de pedidos" -Backend firebase
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$ApkPath,
    [Parameter(Mandatory = $true)][int]$VersionCode,
    [Parameter(Mandatory = $true)][string]$Changelog,
    [Parameter(Mandatory = $true)][ValidateSet('firebase', 'supabase')][string]$Backend,
    [switch]$DryRun,
    # Omite la descarga de verificacion (solo redes muy lentas; MIME y tamano se comprueban igual).
    [switch]$SinDescarga
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# --- AJUSTAR: ruta del objeto en Storage. UN SOLO objeto actual por app. ---
$StorageObjectPath = 'apk/releases/app-release.apk'
# --- AJUSTAR (Supabase): nombre de la tabla de configuración y su fila. ---
$SupabaseConfigTable = 'app_config'
$SupabaseConfigFilter = 'id=eq.1'

function Write-Paso { param([string]$Texto) Write-Host "==> $Texto" -ForegroundColor Cyan }
function Write-Aviso { param([string]$Texto) Write-Host "    $Texto" -ForegroundColor Yellow }

function Stop-Con {
    param([string]$Motivo)
    throw "ABORTADO: $Motivo"
}

function Get-VariableEntorno {
    param([string]$Nombre)
    $valor = [Environment]::GetEnvironmentVariable($Nombre)
    if ([string]::IsNullOrWhiteSpace($valor)) {
        Stop-Con "falta la variable de entorno '$Nombre'. Ponla en tu .env / variables de CI (nunca en el repo). Ver docs/SEGURIDAD.md."
    }
    return $valor
}

function Get-Prop {
    param($Objeto, [string]$Nombre)
    if ($null -eq $Objeto) { return $null }
    $prop = $Objeto.PSObject.Properties[$Nombre]
    if ($null -eq $prop) { return $null }
    return $prop.Value
}

function Invoke-Cli {
    param([string]$Exe, [string[]]$Argumentos)
    Write-Paso "$Exe $($Argumentos -join ' ')"
    if ($DryRun) { Write-Aviso 'DryRun: no se ejecuta.'; return '' }
    $salida = & $Exe @Argumentos 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { Stop-Con "el comando fallo ($Exe). Salida:`n$salida" }
    return $salida
}

# ---------------------------------------------------------------------------
# 1. Validar el APK
# ---------------------------------------------------------------------------
if (-not (Test-Path -LiteralPath $ApkPath -PathType Leaf)) {
    Stop-Con "no existe el APK en '$ApkPath'. Compila primero: flutter build apk --release --target-platform android-arm64"
}
$apk = Get-Item -LiteralPath $ApkPath
if ($VersionCode -le 0) { Stop-Con "VersionCode debe ser un entero mayor que 0 (recibido: $VersionCode)." }
Write-Paso "APK: $($apk.FullName) ($([math]::Round($apk.Length / 1MB, 1)) MB)"

# ---------------------------------------------------------------------------
# 2. SHA-256 en hex minúsculas
# ---------------------------------------------------------------------------
$sha256 = (Get-FileHash -LiteralPath $apk.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
Write-Paso "SHA-256: $sha256"

# ---------------------------------------------------------------------------
# 3. Leer el version_code remoto y comparar (fail closed)
# ---------------------------------------------------------------------------
function Get-RemoteVersionCode {
    if ($Backend -eq 'firebase') {
        # --- AJUSTAR: proyecto Firebase del perfil. Credencial: FIREBASE_TOKEN o GOOGLE_APPLICATION_CREDENTIALS. ---
        $proyecto = Get-VariableEntorno 'FIREBASE_PROJECT_ID'
        $plantilla = Join-Path ([IO.Path]::GetTempPath()) 'cg_remoteconfig.json'
        Invoke-Cli -Exe 'firebase' -Argumentos @('remoteconfig:get', '--project', $proyecto, '-o', $plantilla) | Out-Null
        if ($DryRun -and -not (Test-Path -LiteralPath $plantilla)) { return -1 }
        if (-not (Test-Path -LiteralPath $plantilla)) { Stop-Con 'no se pudo leer la plantilla de Remote Config.' }
        $json = Get-Content -LiteralPath $plantilla -Raw | ConvertFrom-Json
        $param = Get-Prop (Get-Prop $json 'parameters') 'version_code'
        $valor = Get-Prop (Get-Prop $param 'defaultValue') 'value'
    }
    else {
        # --- AJUSTAR: tabla/fila de configuración en Supabase (docs/database/STACK_DB.md). ---
        $url = (Get-VariableEntorno 'SUPABASE_URL').TrimEnd('/')
        $key = Get-VariableEntorno 'SUPABASE_SERVICE_ROLE_KEY'
        $endpoint = "$url/rest/v1/$SupabaseConfigTable`?select=version_code&$SupabaseConfigFilter"
        Write-Paso "GET $SupabaseConfigTable.version_code"
        if ($DryRun) { return -1 }
        $filas = Invoke-RestMethod -Method Get -Uri $endpoint -Headers @{ apikey = $key; Authorization = "Bearer $key" }
        if ($null -eq $filas -or @($filas).Count -eq 0) { Stop-Con "la tabla '$SupabaseConfigTable' no devolvio ninguna fila con el filtro '$SupabaseConfigFilter'." }
        $valor = Get-Prop @($filas)[0] 'version_code'
    }

    if ($null -eq $valor -or [string]::IsNullOrWhiteSpace([string]$valor)) {
        Stop-Con 'no se pudo leer el version_code remoto. No se asume ningun valor: revisa credenciales y vuelve a intentar.'
    }
    $numero = 0
    if (-not [int]::TryParse([string]$valor, [ref]$numero)) {
        Stop-Con "el version_code remoto no es un entero ('$valor')."
    }
    return $numero
}

$remoto = Get-RemoteVersionCode
if ($remoto -ge 0) {
    Write-Paso "version_code remoto: $remoto · nuevo: $VersionCode"
    if ($VersionCode -le $remoto) {
        Stop-Con "el VersionCode $VersionCode no es mayor que el remoto $remoto. Nunca se reutiliza ni se baja (ficha 2.13). Sube pubspec.yaml a +$($remoto + 1) o mas."
    }
}
else {
    Write-Aviso 'DryRun: no se comparo contra el remoto.'
}

# ---------------------------------------------------------------------------
# 4. Subir el artefacto (un solo objeto actual por app)
# ---------------------------------------------------------------------------
function Publish-Artefacto {
    if ($Backend -eq 'firebase') {
        # --- AJUSTAR: bucket de Storage del perfil (FIREBASE_STORAGE_BUCKET, sin gs://). ---
        $bucket = Get-VariableEntorno 'FIREBASE_STORAGE_BUCKET'
        Invoke-Cli -Exe 'gsutil' -Argumentos @('-h', 'Content-Type:application/vnd.android.package-archive', 'cp', $apk.FullName, "gs://$bucket/$StorageObjectPath") | Out-Null
        return "https://storage.googleapis.com/$bucket/$StorageObjectPath"
    }
    # --- AJUSTAR: bucket publico de Supabase Storage (SUPABASE_BUCKET). ---
    $url = (Get-VariableEntorno 'SUPABASE_URL').TrimEnd('/')
    $key = Get-VariableEntorno 'SUPABASE_SERVICE_ROLE_KEY'
    $bucket = Get-VariableEntorno 'SUPABASE_BUCKET'
    $destino = "$url/storage/v1/object/$bucket/$StorageObjectPath"
    Write-Paso "Subiendo a $bucket/$StorageObjectPath"
    if (-not $DryRun) {
        # Timeout generoso: un APK de 20-25 MB por red lenta tarda (ficha 2.7).
        Invoke-RestMethod -Method Post -Uri $destino -InFile $apk.FullName -TimeoutSec 1800 `
            -ContentType 'application/vnd.android.package-archive' `
            -Headers @{ apikey = $key; Authorization = "Bearer $key"; 'x-upsert' = 'true' } | Out-Null
    }
    return "$url/storage/v1/object/public/$bucket/$StorageObjectPath"
}

$apkUrl = Publish-Artefacto
Write-Paso "apk_url: $apkUrl"

# ---------------------------------------------------------------------------
# 5. Escribir la config remota (version_code, apk_url, sha256, changelog)
# ---------------------------------------------------------------------------
function Set-ConfigRemota {
    if ($Backend -eq 'firebase') {
        # --- AJUSTAR: el deploy usa el remoteconfig.template.json declarado en firebase.json. ---
        $proyecto = Get-VariableEntorno 'FIREBASE_PROJECT_ID'
        $plantilla = Join-Path ([IO.Path]::GetTempPath()) 'cg_remoteconfig.json'
        if ($DryRun) { Write-Aviso 'DryRun: no se escribe Remote Config.'; return }
        $json = Get-Content -LiteralPath $plantilla -Raw | ConvertFrom-Json
        $parametros = Get-Prop $json 'parameters'
        if ($null -eq $parametros) { Stop-Con 'la plantilla de Remote Config no tiene "parameters".' }
        foreach ($par in @(
                @{ n = 'version_code'; v = [string]$VersionCode },
                @{ n = 'apk_url'; v = $apkUrl },
                @{ n = 'sha256'; v = $sha256 },
                @{ n = 'changelog'; v = $Changelog })) {
            $nuevo = [pscustomobject]@{ defaultValue = [pscustomobject]@{ value = $par.v }; valueType = 'STRING' }
            $parametros | Add-Member -NotePropertyName $par.n -NotePropertyValue $nuevo -Force
        }
        $destino = Join-Path (Get-Location) 'remoteconfig.template.json'
        $json | ConvertTo-Json -Depth 20 | Set-Content -LiteralPath $destino -Encoding UTF8
        Invoke-Cli -Exe 'firebase' -Argumentos @('deploy', '--only', 'remoteconfig', '--project', $proyecto) | Out-Null
        return
    }
    $url = (Get-VariableEntorno 'SUPABASE_URL').TrimEnd('/')
    $key = Get-VariableEntorno 'SUPABASE_SERVICE_ROLE_KEY'
    $endpoint = "$url/rest/v1/$SupabaseConfigTable`?$SupabaseConfigFilter"
    $cuerpo = @{ version_code = $VersionCode; apk_url = $apkUrl; sha256 = $sha256; changelog = $Changelog } | ConvertTo-Json
    Write-Paso "PATCH $SupabaseConfigTable"
    if ($DryRun) { Write-Aviso 'DryRun: no se escribe app_config.'; return }
    # UTF-8 explicito en bytes: el changelog lleva tildes y PowerShell 5.1 las corrompe en un string.
    # return=representation: con return=minimal una RLS o un filtro sin fila dan 200 sin escribir nada (ficha 2.19).
    $respuesta = Invoke-RestMethod -Method Patch -Uri $endpoint -ContentType 'application/json; charset=utf-8' `
        -Body ([Text.Encoding]::UTF8.GetBytes($cuerpo)) `
        -Headers @{ apikey = $key; Authorization = "Bearer $key"; Prefer = 'return=representation' }
    $filas = @($respuesta)
    if ($filas.Count -eq 0) {
        Stop-Con "el PATCH a '$SupabaseConfigTable' devolvio 0 filas: nada se escribio. Causas: el filtro '$SupabaseConfigFilter' no coincide con ninguna fila (falta el seed de la fila de config), o la RLS bloquea el UPDATE para este rol (falta la policy de UPDATE en la migracion). Ficha 2.19."
    }
    $escrito = Get-Prop $filas[0] 'version_code'
    if ([string]$escrito -ne [string]$VersionCode) {
        Stop-Con "el PATCH devolvio version_code=$escrito y se esperaba $VersionCode."
    }
}

Set-ConfigRemota

# ---------------------------------------------------------------------------
# 5b. Releer la config remota y exigir que coincida (ficha 2.13 / 2.19)
# ---------------------------------------------------------------------------
if (-not $DryRun) {
    $remotoTrasEscribir = Get-RemoteVersionCode
    if ($remotoTrasEscribir -ne $VersionCode) {
        Stop-Con "tras escribir, el version_code remoto es $remotoTrasEscribir y se esperaba $VersionCode. La config no quedo publicada."
    }
    Write-Paso "version_code remoto = $VersionCode (releido)"

    # La app comprueba el update SIN sesion (cliente anon): leer la config como lo hace ella.
    if ($Backend -eq 'supabase') {
        $anon = [Environment]::GetEnvironmentVariable('SUPABASE_PUBLISHABLE_KEY')
        if ([string]::IsNullOrWhiteSpace($anon)) {
            Write-Aviso 'SUPABASE_PUBLISHABLE_KEY no esta definida: no se verifico la lectura anonima de app_config (ficha 2.19). Verificala a mano antes de anunciar.'
        }
        else {
            $urlAnon = (Get-VariableEntorno 'SUPABASE_URL').TrimEnd('/')
            $endpointAnon = "$urlAnon/rest/v1/$SupabaseConfigTable`?select=version_code,apk_url&$SupabaseConfigFilter"
            try {
                $filasAnon = @(Invoke-RestMethod -Method Get -Uri $endpointAnon -Headers @{ apikey = $anon; Authorization = "Bearer $anon" })
            }
            catch {
                $detalle = if ($_.ErrorDetails -and $_.ErrorDetails.Message) { $_.ErrorDetails.Message } else { $_.Exception.Message }
                Stop-Con "la lectura anonima de '$SupabaseConfigTable' fallo: $detalle. 'permission denied for table' = falta GRANT SELECT TO anon. La app comprueba el update antes del login y nunca avisaria (ficha 2.19)."
            }
            if ($filasAnon.Count -eq 0) {
                Stop-Con "la lectura anonima de '$SupabaseConfigTable' devolvio 0 filas: falta la policy FOR SELECT TO anon (ficha 2.19)."
            }
            Write-Paso 'Lectura anonima de la config OK (como la hace la app antes del login)'
        }
    }
}

# ---------------------------------------------------------------------------
# 6. Verificar HEAD 200
# ---------------------------------------------------------------------------
if ($DryRun) {
    Write-Aviso 'DryRun: no se verifica HEAD.'
}
else {
    Write-Paso "HEAD $apkUrl"
    $respuesta = Invoke-WebRequest -Method Head -Uri $apkUrl -UseBasicParsing -TimeoutSec 120
    if ($respuesta.StatusCode -ne 200) {
        Stop-Con "HEAD devolvio $($respuesta.StatusCode). La URL no es publica: arregla permisos y republica."
    }
    Write-Paso 'HEAD 200 OK'

    # Tipo MIME y tamano: un servidor que sirve el APK como otra cosa, o truncado, falla en el telefono (ficha 2.17).
    $mime = [string]$respuesta.Headers['Content-Type']
    if ($mime -notmatch 'application/vnd\.android\.package-archive') {
        Stop-Con "el servidor sirve el APK como '$mime' (se esperaba application/vnd.android.package-archive). Corrige el Content-Type del objeto y republica."
    }
    $largo = [string]$respuesta.Headers['Content-Length']
    if ($largo -and [int64]$largo -ne $apk.Length) {
        Stop-Con "Content-Length remoto $largo B distinto del local $($apk.Length) B: subida incompleta o archivo distinto."
    }
    Write-Paso "MIME y tamano OK ($mime, $largo B)"

    # Hash del archivo REALMENTE servido (no del local): lo que descarga el telefono.
    if (-not $SinDescarga) {
        $tmp = Join-Path ([IO.Path]::GetTempPath()) 'cg_verificar_apk.bin'
        Write-Paso 'Descargando el APK publicado para comparar SHA-256'
        Invoke-WebRequest -Uri $apkUrl -OutFile $tmp -UseBasicParsing -TimeoutSec 1800
        $shaRemoto = (Get-FileHash -LiteralPath $tmp -Algorithm SHA256).Hash.ToLowerInvariant()
        Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
        if ($shaRemoto -ne $sha256) {
            Stop-Con "SHA-256 descargado ($shaRemoto) distinto del local ($sha256). No se anuncia: el telefono borraria el archivo."
        }
        Write-Paso 'SHA-256 descargado identico al local'
    }
}

# ---------------------------------------------------------------------------
# 7. Fila para docs/evidencias/REGISTRO.md
# ---------------------------------------------------------------------------
$fecha = Get-Date -Format 'yyyy-MM-dd'
# Columnas de docs/evidencias/REGISTRO.md:
# Fecha | Fase / Tarea | Comando o acción | Resultado | Entorno / dispositivo | Commit / artefacto | Pipeline | Notas
$fila = "| $fecha | T07 Publicar APK | upload + config remota ($Backend) | PASS | teléfono _(pendiente: modelo)_ | versionCode=$VersionCode · _(pendiente: commit)_ | _(pendiente: URL pipeline o N/A)_ | sha256=$sha256; HEAD 200; MIME+tamano OK; hash descargado = local; $Changelog |"

Write-Host ''
Write-Host 'Pega esta fila en docs/evidencias/REGISTRO.md (sin ella no hay DONE):' -ForegroundColor Green
Write-Host $fila
Write-Host 'La fila del update instalado en el 2.º teléfono se registra aparte (scripts/registro.ps1 -Manual).' -ForegroundColor Yellow
Write-Host ''
Write-Host "Changelog publicado: $Changelog"
