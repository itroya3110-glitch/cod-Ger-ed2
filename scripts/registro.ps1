<#
.SYNOPSIS
    Escribe la fila de evidencia en docs/evidencias/REGISTRO.md (puerta DONE del kit).

.DESCRIPTION
    Dos modos:
      -Comando  : ejecuta el comando, captura el codigo de salida y registra PASS/FAIL segun el resultado.
      -Manual   : registra un paso observado a mano (smoke en dispositivo, push, offline, update).
    La fila incluye fecha, tarea, accion, resultado, entorno, commit y pipeline.
    Sin fila PASS no hay DONE: ver docs/RECETA_MENOS_REWORK.md.

.EXAMPLE
    .\scripts\registro.ps1 -Tarea "T05" -Comando "flutter test"
.EXAMPLE
    .\scripts\registro.ps1 -Tarea "T-PUSH" -Manual "Ops recibe push en background" -Entorno "Android fisico" -Resultado PASS
.EXAMPLE
    .\scripts\registro.ps1 -Tarea "T07" -Manual "Sin canal APK directo" -Resultado NA
#>
[CmdletBinding(DefaultParameterSetName = 'Comando')]
param(
    [Parameter(Mandatory = $true)]
    [string]$Tarea,

    [Parameter(Mandatory = $true, ParameterSetName = 'Comando')]
    [string]$Comando,

    [Parameter(Mandatory = $true, ParameterSetName = 'Manual')]
    [string]$Manual,

    # Donde se observo. Para smoke de producto: el dispositivo del perfil, no el emulador.
    [string]$Entorno = 'local',

    # En modo -Manual es obligatorio decidirlo; en modo -Comando lo decide el codigo de salida.
    [ValidateSet('PASS', 'FAIL', 'NA')]
    [string]$Resultado,

    # URL del pipeline del remoto (GitHub Actions o GitLab CI) si aplica.
    [string]$Pipeline = '',

    [string]$Notas = '',

    [string]$RegistroPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# --- Localizar el REGISTRO (por defecto, relativo a la raiz del kit) ---
if (-not $RegistroPath) {
    $raiz = Split-Path -Parent $PSScriptRoot
    $RegistroPath = Join-Path $raiz 'docs\evidencias\REGISTRO.md'
}
if (-not (Test-Path -LiteralPath $RegistroPath)) {
    throw "No existe $RegistroPath. Sin REGISTRO no hay puerta DONE: crealo antes de continuar."
}

$marca = '<!-- registro:fin'
$tick  = [char]0x60   # backtick, para no pelear con el escapado de PowerShell

# --- Commit actual (si el proyecto es un repo git) ---
$commit = 'sin-git'
try {
    $sha = (& git rev-parse --short HEAD 2>$null)
    if ($LASTEXITCODE -eq 0 -and $sha) {
        $commit = $sha.Trim()
        $sucio = (& git status --porcelain 2>$null)
        if ($sucio) { $commit = $commit + ' (arbol sucio)' }
    }
} catch {
    # Sin git: se registra igual, pero la fila pierde trazabilidad.
    $commit = 'sin-git'
}

# --- Ejecutar o registrar ---
$accion = ''
$salidaCola = ''

if ($PSCmdlet.ParameterSetName -eq 'Comando') {
    $accion = $Comando
    Write-Host ">> $Comando" -ForegroundColor Cyan

    $salida = & cmd /c "$Comando 2>&1"
    $code = $LASTEXITCODE
    $salida | ForEach-Object { Write-Host $_ }

    if (-not $Resultado) {
        if ($code -eq 0) { $Resultado = 'PASS' } else { $Resultado = 'FAIL' }
    }

    if ($code -ne 0) {
        $ultimas = ($salida | Select-Object -Last 2) -join ' / '
        $salidaCola = 'exit ' + $code + ' - ' + $ultimas
    } else {
        $salidaCola = 'exit 0'
    }
} else {
    $accion = $Manual
    if (-not $Resultado) {
        throw "En modo -Manual hay que indicar -Resultado PASS, FAIL o NA. El kit no asume exitos."
    }
}

if ($Resultado -eq 'NA' -and -not $Notas -and $PSCmdlet.ParameterSetName -eq 'Comando') {
    throw "Un N/A sin motivo no cierra nada. Escribe el motivo en -Notas."
}

# --- Componer la fila ---
$notasFinal = @($Notas, $salidaCola) | Where-Object { $_ }
$notasTexto = ($notasFinal -join ' | ') -replace '\|', '/'
$accionTexto = $accion -replace '\|', '/'
$fecha = Get-Date -Format 'yyyy-MM-dd HH:mm'

switch ($Resultado) {
    'PASS' { $resultadoTexto = '**PASS**' }
    'FAIL' { $resultadoTexto = '**FAIL**' }
    'NA'   { $resultadoTexto = $tick + 'N/A' + $tick }
}

$accionCelda = $tick + $accionTexto + $tick
$fila = '| ' + $fecha + ' | ' + $Tarea + ' | ' + $accionCelda + ' | ' + $resultadoTexto + ' | ' + $Entorno + ' | ' + $commit + ' | ' + $Pipeline + ' | ' + $notasTexto + ' |'

# --- Insertar antes de la marca de fin ---
$contenido = @(Get-Content -LiteralPath $RegistroPath -Encoding UTF8)
$linea = $contenido | Select-String -SimpleMatch $marca | Select-Object -First 1
if (-not $linea) {
    throw "Falta la marca '$marca' en $RegistroPath. Restaurala para que el script sepa donde insertar."
}
$idx = $linea.LineNumber

$nuevo = @()
if ($idx -gt 1) { $nuevo += $contenido[0..($idx - 2)] }
$nuevo += $fila
$nuevo += $contenido[($idx - 1)..($contenido.Count - 1)]
Set-Content -LiteralPath $RegistroPath -Value $nuevo -Encoding UTF8

Write-Host ''
Write-Host 'Registrado en docs/evidencias/REGISTRO.md:' -ForegroundColor Green
Write-Host $fila

if ($Resultado -eq 'FAIL') {
    Write-Host 'FAIL registrado. La tarea NO se marca DONE.' -ForegroundColor Yellow
    exit 1
}
