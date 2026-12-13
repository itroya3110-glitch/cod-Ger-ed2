<#
.SYNOPSIS
    Suma los minutos de docs/BITACORA_DESARROLLO.md y avisa si el TOTAL no cuadra.

.DESCRIPTION
    El TOTAL se calculaba a mano y se desfasaba: se anadian filas y la suma quedaba vieja
    (el cobro y la Fase 7 se apoyan en ese numero). Este script:
      - suma solo filas reales (fecha aaaa-mm-dd y minutos numericos); las filas
        "_(sin registro)_" no se estiman, se listan aparte;
      - compara cada fila con Inicio/Fin (avisa si los minutos no coinciden);
      - compara la suma con la fila TOTAL y con la tabla "Totales para cierre";
      - con -Actualizar reescribe la fila TOTAL y la tabla de totales.
    Exit 0 = cuadra ? 1 = no cuadra (sin -Actualizar) ? 2 = archivo/formato no valido.

.EXAMPLE
    ./scripts/bitacora_totales.ps1
.EXAMPLE
    ./scripts/bitacora_totales.ps1 -Actualizar
#>

[CmdletBinding()]
param(
    [string]$Ruta = 'docs/BITACORA_DESARROLLO.md',
    [switch]$Actualizar
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $Ruta -PathType Leaf)) {
    Write-Host "No existe '$Ruta'." -ForegroundColor Yellow
    exit 2
}

$lineas = @(Get-Content -LiteralPath $Ruta -Encoding UTF8)
$cruz = [string][char]0x2612   # casilla marcada

function Get-Celdas {
    param([string]$Linea)
    $partes = $Linea.Trim().Trim('|').Split('|')
    return @($partes | ForEach-Object { $_.Trim() })
}

# --- Seccion "Sesiones": filas reales ---
$sesiones = @()
$sinRegistro = @()
$avisos = @()
$enSesiones = $false
foreach ($l in $lineas) {
    if ($l -match '^##\s+Sesiones\s*$') { $enSesiones = $true; continue }
    if ($enSesiones -and $l -match '^##\s') { break }
    if (-not $enSesiones -or $l -notmatch '^\|') { continue }
    $c = Get-Celdas $l
    if ($c.Count -lt 8) { continue }
    if ($c[0] -notmatch '^\d{4}-\d{2}-\d{2}$') { continue }   # cabecera, TOTAL y plantillas fuera

    $minutos = $null
    if ($c[4] -match '^\d+$') { $minutos = [int]$c[4] } else { $sinRegistro += "sesion $($c[1]) ($($c[0]))" }

    if ($null -ne $minutos -and $c[2] -match '^(\d{1,2}):(\d{2})$' ) {
        $ini = [int]$Matches[1] * 60 + [int]$Matches[2]
        if ($c[3] -match '^(\d{1,2}):(\d{2})$') {
            $fin = [int]$Matches[1] * 60 + [int]$Matches[2]
            $delta = $fin - $ini
            if ($delta -lt 0) { $delta += 1440 }
            if ($delta -ne $minutos) { $avisos += "sesion $($c[1]): Inicio-Fin = $delta min pero la columna Minutos dice $minutos" }
        }
    }
    $sesiones += [pscustomobject]@{ Sesion = $c[1]; Minutos = $minutos; Bloqueo = $c[7] }
}

if ($sesiones.Count -eq 0) {
    Write-Host 'La bitacora no tiene filas reales todavia (nada que sumar).' -ForegroundColor Yellow
    exit 0
}

$total = ($sesiones | Where-Object { $null -ne $_.Minutos } | Measure-Object -Property Minutos -Sum).Sum
if ($null -eq $total) { $total = 0 }
$conMinutos = @($sesiones | Where-Object { $null -ne $_.Minutos }).Count
$conBloqueo = @($sesiones | Where-Object { $_.Bloqueo -notmatch '^(?i)(ninguno|_\(.*\)_|)$' }).Count
$horas = [math]::Round($total / 60, 1).ToString([Globalization.CultureInfo]::InvariantCulture).Replace('.', ',')
$fichas = @($lineas | Where-Object { $_ -match [regex]::Escape("$cruz S") }).Count

# --- Fila TOTAL actual ---
$idxTotal = -1
for ($i = 0; $i -lt $lineas.Count; $i++) { if ($lineas[$i] -match '^\|\s*\*\*TOTAL\*\*') { $idxTotal = $i; break } }
if ($idxTotal -lt 0) { Write-Host 'No hay fila "| **TOTAL** ..." en la tabla de sesiones.' -ForegroundColor Yellow; exit 2 }
$totalDeclarado = $null
if ((Get-Celdas $lineas[$idxTotal])[4] -match '(\d+)') { $totalDeclarado = [int]$Matches[1] }

# --- Informe ---
Write-Host ''
Write-Host "Bitacora: $Ruta" -ForegroundColor Cyan
Write-Host "  Sesiones con minutos : $conMinutos  ->  suma = $total min ($horas h)"
Write-Host "  Fila TOTAL declarada : $(if ($null -eq $totalDeclarado) { '_(sin numero)_' } else { "$totalDeclarado min" })"
Write-Host "  Sesiones con bloqueo : $conBloqueo   Fichas de lecciones: $fichas"
if ($sinRegistro.Count -gt 0) {
    Write-Host "  Sin registro de minutos (NO se estiman, no suman): $($sinRegistro -join ', ')" -ForegroundColor Yellow
}
foreach ($a in $avisos) { Write-Host "  AVISO: $a" -ForegroundColor Yellow }

# --- Minutos por bloque no puede superar el total ---
$enBloques = $false; $sumaBloques = 0
foreach ($l in $lineas) {
    if ($l -match '^##\s+Minutos por bloque') { $enBloques = $true; continue }
    if ($enBloques -and $l -match '^##\s') { break }
    if (-not $enBloques -or $l -notmatch '^\|') { continue }
    $c = Get-Celdas $l
    if ($c.Count -ge 3 -and $c[2] -match '^\d+$') { $sumaBloques += [int]$c[2] }
}
if ($sumaBloques -gt $total) {
    Write-Host "  AVISO: los bloques suman $sumaBloques min, mas que el total de sesiones ($total)." -ForegroundColor Yellow
}

$cuadra = ($totalDeclarado -eq $total)
if ($cuadra) {
    Write-Host "  TOTAL coherente con las filas." -ForegroundColor Green
}
else {
    Write-Host "  TOTAL NO cuadra: filas suman $total, la fila TOTAL dice $(if ($null -eq $totalDeclarado) { 'nada' } else { $totalDeclarado })." -ForegroundColor Red
}

if (-not $Actualizar) {
    if (-not $cuadra) { Write-Host '  Corrige con: ./scripts/bitacora_totales.ps1 -Actualizar' -ForegroundColor Yellow; exit 1 }
    exit 0
}

# --- Actualizar fila TOTAL y tabla "Totales para cierre" ---
$raya = [string][char]0x2014
$lineas[$idxTotal] = "| **TOTAL** | $raya | $raya | $raya | **$total** | $raya | **$horas h acumuladas** | $raya |"
for ($i = 0; $i -lt $lineas.Count; $i++) {
    if ($lineas[$i] -match '^\|\s*Sesiones registradas\s*\|')      { $lineas[$i] = "| Sesiones registradas | $($sesiones.Count) |" }
    elseif ($lineas[$i] -match '^\|\s*Minutos totales\s*\|')       { $lineas[$i] = "| Minutos totales | $total |" }
    elseif ($lineas[$i] -match '^\|\s*Horas totales')              { $lineas[$i] = "| Horas totales (minutos $([char]0x00F7) 60) | $horas |" }
    elseif ($lineas[$i] -match '^\|\s*Sesiones con bloqueo\s*\|')  { $lineas[$i] = "| Sesiones con bloqueo | $conBloqueo |" }
    elseif ($lineas[$i] -match '^\|\s*Fichas de lecciones')        { $lineas[$i] = "| Fichas de lecciones a$([char]0x00F1)adidas | $fichas |" }
}
Set-Content -LiteralPath $Ruta -Value $lineas -Encoding UTF8
Write-Host "  Actualizado: TOTAL = $total min ($horas h) y tabla 'Totales para cierre'." -ForegroundColor Green
exit 0


