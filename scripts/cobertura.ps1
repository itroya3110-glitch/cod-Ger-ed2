<#
.SYNOPSIS
    Mide la cobertura de tests de la capa de dominio y falla si baja del umbral.

.DESCRIPTION
    Proyecto completo: toda funcion que decide, calcula, valida, transforma o
    autoriza necesita test antes de cerrar la tarea (docs/PRUEBAS_AUTOMATIZABLES.md).
    Este script convierte esa regla en un numero verificable y lista lo que falta.

    Mide SOLO las rutas de dominio: la fontaneria de UI no entra, para que el numero
    signifique algo y nadie infle la cobertura con tests de widget.

    Codigos de salida: 0 OK · 1 por debajo del umbral o archivo sin cubrir · 2 mal configurado.

.EXAMPLE
    .\scripts\cobertura.ps1
.EXAMPLE
    .\scripts\cobertura.ps1 -Umbral 95 -Rutas lib/dominio,lib/aplicacion -Registrar -Tarea "T06"
.EXAMPLE
    .\scripts\cobertura.ps1 -UsarLcovExistente   # no re-ejecuta los tests
#>
[CmdletBinding()]
param(
    # Porcentaje minimo de lineas cubiertas en la capa de dominio.
    [int]$Umbral = 90,

    # AJUSTAR: carpetas donde vive la logica de negocio del proyecto.
    [string[]]$Rutas = @('lib/dominio', 'lib/domain', 'lib/aplicacion', 'lib/application', 'lib/core/dominio'),

    # Comando de tests del stack. AJUSTAR si no es Flutter.
    [string]$ComandoTests = 'flutter test --coverage',

    [string]$LcovPath = 'coverage/lcov.info',

    [switch]$UsarLcovExistente,

    [switch]$Registrar,

    [string]$Tarea = 'COBERTURA'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Comprimir-Rangos {
    param([int[]]$Numeros)
    if ($Numeros.Count -eq 0) { return '' }
    $orden = $Numeros | Sort-Object -Unique
    $partes = @()
    $ini = $orden[0]; $prev = $orden[0]
    foreach ($n in $orden[1..($orden.Count - 1)]) {
        if ($n -eq $prev + 1) { $prev = $n; continue }
        if ($ini -eq $prev) { $partes += "$ini" } else { $partes += "$ini-$prev" }
        $ini = $n; $prev = $n
    }
    if ($ini -eq $prev) { $partes += "$ini" } else { $partes += "$ini-$prev" }
    return ($partes -join ', ')
}

# --- 1. Ejecutar tests ---
if (-not $UsarLcovExistente) {
    Write-Host ">> $ComandoTests" -ForegroundColor Cyan
    & cmd /c "$ComandoTests 2>&1" | ForEach-Object { Write-Host $_ }
    if ($LASTEXITCODE -ne 0) {
        Write-Host ''
        Write-Host 'Los tests fallan. No se mide cobertura sobre una suite roja.' -ForegroundColor Red
        Write-Host 'Lee el primer test rojo antes de tocar nada (regla 22, docs/DIAGNOSTICO_POR_LOGS.md).' -ForegroundColor Yellow
        exit 1
    }
}

if (-not (Test-Path -LiteralPath $LcovPath)) {
    Write-Host "No existe '$LcovPath'. Genera cobertura con: $ComandoTests" -ForegroundColor Yellow
    exit 2
}

# --- 2. Parsear lcov ---
$archivos = @{}
$actual = $null
foreach ($linea in (Get-Content -LiteralPath $LcovPath)) {
    if ($linea.StartsWith('SF:')) {
        $actual = $linea.Substring(3).Trim().Replace('\', '/')
        if (-not $archivos.ContainsKey($actual)) {
            $archivos[$actual] = [pscustomobject]@{ Total = 0; Cubiertas = 0; SinCubrir = @() }
        }
        continue
    }
    if ($null -ne $actual -and $linea.StartsWith('DA:')) {
        $partes = $linea.Substring(3).Split(',')
        $nro = [int]$partes[0]
        $hits = [int]$partes[1]
        $archivos[$actual].Total++
        if ($hits -gt 0) { $archivos[$actual].Cubiertas++ } else { $archivos[$actual].SinCubrir += $nro }
        continue
    }
    if ($linea.StartsWith('end_of_record')) { $actual = $null }
}

# --- 3. Filtrar a la capa de dominio ---
$rutasNorm = $Rutas | ForEach-Object { $_.Replace('\', '/').TrimEnd('/').ToLower() }
$dominio = @()
foreach ($k in $archivos.Keys) {
    $kl = $k.ToLower()
    foreach ($r in $rutasNorm) {
        if ($kl -like "*$r/*" -or $kl -like "$r/*") {
            $dominio += [pscustomobject]@{
                Archivo   = $k
                Total     = $archivos[$k].Total
                Cubiertas = $archivos[$k].Cubiertas
                SinCubrir = $archivos[$k].SinCubrir
                Pct       = if ($archivos[$k].Total -gt 0) { [math]::Round(100.0 * $archivos[$k].Cubiertas / $archivos[$k].Total, 1) } else { 100 }
            }
            break
        }
    }
}

if ($dominio.Count -eq 0) {
    Write-Host ''
    Write-Host "Ningun archivo de $LcovPath cae en las rutas de dominio: $($Rutas -join ', ')" -ForegroundColor Yellow
    Write-Host 'O la logica de negocio no esta separada de la UI, o hay que pasar -Rutas con las carpetas reales.' -ForegroundColor Yellow
    Write-Host 'Sin capa de dominio identificable, la cobertura no significa nada: ver docs/PRUEBAS_AUTOMATIZABLES.md.' -ForegroundColor Yellow
    exit 2
}

# --- 4. Informe ---
$totLineas = ($dominio | Measure-Object -Property Total -Sum).Sum
$totCub    = ($dominio | Measure-Object -Property Cubiertas -Sum).Sum
$global    = if ($totLineas -gt 0) { [math]::Round(100.0 * $totCub / $totLineas, 1) } else { 0 }

Write-Host ''
Write-Host "Cobertura de dominio: $global% ($totCub/$totLineas lineas, $($dominio.Count) archivos)" -ForegroundColor Cyan
Write-Host "Umbral exigido: $Umbral%"
Write-Host ''

$sinTocar  = @($dominio | Where-Object { $_.Pct -eq 0 })
$flojos    = @($dominio | Where-Object { $_.Pct -gt 0 -and $_.Pct -lt $Umbral })

if ($sinTocar.Count -gt 0) {
    Write-Host "SIN NINGUN TEST ($($sinTocar.Count))" -ForegroundColor Red
    foreach ($f in $sinTocar) { Write-Host "  - $($f.Archivo)  0% ($($f.Total) lineas)" }
    Write-Host ''
}

if ($flojos.Count -gt 0) {
    Write-Host "POR DEBAJO DEL UMBRAL ($($flojos.Count))" -ForegroundColor Yellow
    foreach ($f in ($flojos | Sort-Object Pct)) {
        Write-Host "  - $($f.Archivo)  $($f.Pct)%"
        Write-Host "      lineas sin cubrir: $(Comprimir-Rangos -Numeros $f.SinCubrir)"
    }
    Write-Host ''
}

$ok = ($global -ge $Umbral) -and ($sinTocar.Count -eq 0)

if ($ok) {
    Write-Host "Cobertura de dominio OK." -ForegroundColor Green
} else {
    Write-Host "Cobertura insuficiente: falta test de las funciones listadas arriba." -ForegroundColor Red
    Write-Host "Escribe el test de la regla, no un test por getter (docs/PRUEBAS_AUTOMATIZABLES.md)." -ForegroundColor Yellow
}

if ($Registrar) {
    $resultado = if ($ok) { 'PASS' } else { 'FAIL' }
    $script = Join-Path $PSScriptRoot 'registro.ps1'
    & $script -Tarea $Tarea -Manual "Cobertura de dominio (scripts/cobertura.ps1)" -Resultado $resultado -Notas "$global% sobre umbral $Umbral%; sin tests=$($sinTocar.Count)"
}

if (-not $ok) { exit 1 }
