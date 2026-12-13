<#
.SYNOPSIS
    Auditoria mecanica del codigo de UI: lo que antes se miraba pantalla por pantalla.

.DESCRIPTION
    Cajon B de docs/PRUEBAS_AUTOMATIZABLES.md. No sustituye la auditoria visual
    (docs/AUDITORIA_VISUAL.md): le quita el trabajo repetitivo.

    Bloqueantes (exit 1): onPressed/onTap vacio, catch vacio, placeholders,
    datos de ejemplo fuera de tests, valores visuales cableados fuera del tema.
    Avisos (no bloquean): print() en produccion, rutas sin entrada de navegacion.

.EXAMPLE
    .\scripts\auditar_ui.ps1
.EXAMPLE
    .\scripts\auditar_ui.ps1 -Ruta lib -Registrar -Tarea "T06"
#>
[CmdletBinding()]
param(
    # Carpeta de codigo fuente a revisar.
    [string]$Ruta = 'lib',

    # Extensiones a revisar. AJUSTAR si el stack no es Flutter.
    [string[]]$Extensiones = @('*.dart'),

    # Archivos donde SI puede vivir un valor visual literal (el tema).
    # AJUSTAR si la carpeta del tema se llama de otra forma.
    [string]$PatronArchivosTema = '(tema|theme|estilos|design_system|tokens)',

    # Desactiva el control del tema (proyectos sin T-TEMA cerrada).
    [switch]$SinControlDeTema,

    # Escribe la fila de evidencia en el REGISTRO con scripts/registro.ps1.
    [switch]$Registrar,

    [string]$Tarea = 'AUDIT-UI'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $Ruta)) {
    Write-Host "No existe la carpeta '$Ruta'. Indica la ruta del codigo con -Ruta." -ForegroundColor Yellow
    exit 2
}

# Archivos de codigo, excluyendo tests y generados.
$archivos = @(Get-ChildItem -Path $Ruta -Recurse -File -Include $Extensiones |
    Where-Object { $_.FullName -notmatch '\\(test|tests|\.dart_tool|build)\\' } |
    Where-Object { $_.Name -notmatch '\.(g|freezed|mocks)\.dart$' })

if ($archivos.Count -eq 0) {
    Write-Host "No se encontro codigo en '$Ruta'." -ForegroundColor Yellow
    exit 2
}

# Patron, descripcion, bloqueante
$reglas = @(
    @{ Patron = '(onPressed|onTap|onLongPress)\s*:\s*\(\s*\)\s*(async\s*)?\{\s*\}'; Que = 'Accion vacia (boton que no hace nada)'; Bloquea = $true },
    @{ Patron = 'catch\s*\([^)]*\)\s*\{\s*\}';                                      Que = 'catch vacio (error tirado a la basura)'; Bloquea = $true },
    @{ Patron = '(?i)(pr[oó]ximamente|coming soon|en construcci[oó]n|not implemented)'; Que = 'Placeholder visible al usuario'; Bloquea = $true },
    @{ Patron = '(?i)//\s*(TODO|FIXME)';                                            Que = 'TODO/FIXME en codigo de produccion'; Bloquea = $true },
    @{ Patron = '(?i)\b(SampleData|mockData|fakeData|dummyData|datosDePrueba)\b';   Que = 'Datos de ejemplo fuera de tests'; Bloquea = $true },
    @{ Patron = '(?i)\bthrow\s+UnimplementedError\b';                               Que = 'Metodo sin implementar'; Bloquea = $true },
    @{ Patron = "\.order\(\s*['""][^'""]+['""]\s*\)";                               Que = ".order('col') sin ascending: el default de postgrest Dart es DESCENDENTE (escribir ascending: true/false a proposito)"; Bloquea = $true },
    @{ Patron = '^\s*print\s*\(';                                                   Que = 'print() en produccion (usar logger)'; Bloquea = $false },
    @{ Patron = '(?i)\b(bot[oó]n|pantalla|men[uú])\s+de\s+(demo|prueba|QA)\b';      Que = 'Atajo de demo/QA en la UI'; Bloquea = $false }
)

$hallazgos = @()

foreach ($regla in $reglas) {
    $encontrados = Select-String -Path $archivos.FullName -Pattern $regla.Patron -AllMatches -ErrorAction SilentlyContinue
    foreach ($h in $encontrados) {
        $hallazgos += [pscustomobject]@{
            Que      = $regla.Que
            Bloquea  = $regla.Bloquea
            Archivo  = (Resolve-Path -LiteralPath $h.Path -Relative)
            Linea    = $h.LineNumber
            Texto    = $h.Line.Trim()
        }
    }
}

# --- Valores visuales cableados fuera del tema (control 6b, regla 23) ---
# El tema manda: las pantallas leen color, tamano y radio de Theme.of(context).
if (-not $SinControlDeTema) {
    $archivosPantalla = @($archivos | Where-Object { $_.FullName -notmatch $PatronArchivosTema })

    $reglasTema = @(
        @{ Patron = 'Color\s*\(\s*0x[0-9a-fA-F]{6,8}\s*\)'; Que = 'Color cableado fuera del tema (usar ColorScheme)' },
        @{ Patron = '\bColors\.[a-zA-Z]+';                   Que = 'Paleta Colors.* directa fuera del tema' },
        @{ Patron = 'fontSize\s*:\s*\d';                     Que = 'Tamano de texto cableado (usar TextTheme)' },
        @{ Patron = 'BorderRadius\.circular\s*\(\s*\d';      Que = 'Radio cableado (usar la forma del tema)' }
    )

    foreach ($regla in $reglasTema) {
        if ($archivosPantalla.Count -eq 0) { break }
        $encontrados = Select-String -Path $archivosPantalla.FullName -Pattern $regla.Patron -AllMatches -ErrorAction SilentlyContinue
        foreach ($h in $encontrados) {
            $hallazgos += [pscustomobject]@{
                Que     = $regla.Que
                Bloquea = $true
                Archivo = (Resolve-Path -LiteralPath $h.Path -Relative)
                Linea   = $h.LineNumber
                Texto   = $h.Line.Trim()
            }
        }
    }
}

# --- Rutas declaradas sin entrada de navegacion visible (aviso) ---
# Heuristica: cada path de GoRoute deberia aparecer en algun push/go del codigo.
$rutas = Select-String -Path $archivos.FullName -Pattern "path\s*:\s*['""]([^'""]+)['""]" -AllMatches -ErrorAction SilentlyContinue
foreach ($r in $rutas) {
    foreach ($m in $r.Matches) {
        $path = $m.Groups[1].Value
        if ($path -eq '/' -or $path.Length -lt 2) { continue }
        $usos = Select-String -Path $archivos.FullName -Pattern ([regex]::Escape($path)) -ErrorAction SilentlyContinue
        if (($usos | Measure-Object).Count -le 1) {
            $hallazgos += [pscustomobject]@{
                Que     = "Ruta sin entrada visible (posible pantalla huerfana): $path"
                Bloquea = $false
                Archivo = (Resolve-Path -LiteralPath $r.Path -Relative)
                Linea   = $r.LineNumber
                Texto   = $r.Line.Trim()
            }
        }
    }
}

# --- Informe ---
Write-Host ''
Write-Host "Auditoria de UI sobre '$Ruta' ($($archivos.Count) archivos)" -ForegroundColor Cyan
Write-Host ''

$bloqueantes = @($hallazgos | Where-Object { $_.Bloquea })
$avisos      = @($hallazgos | Where-Object { -not $_.Bloquea })

function Mostrar {
    param($Lista, [string]$Titulo, [string]$Color)
    if ($Lista.Count -eq 0) { return }
    Write-Host "$Titulo ($($Lista.Count))" -ForegroundColor $Color
    foreach ($g in ($Lista | Group-Object Que)) {
        Write-Host "  - $($g.Name)" -ForegroundColor $Color
        foreach ($h in $g.Group) {
            Write-Host "      $($h.Archivo):$($h.Linea)  $($h.Texto)"
        }
    }
    Write-Host ''
}

Mostrar -Lista $bloqueantes -Titulo 'BLOQUEANTES' -Color 'Red'
Mostrar -Lista $avisos -Titulo 'AVISOS (no bloquean)' -Color 'Yellow'

$resumen = "bloqueantes=$($bloqueantes.Count) avisos=$($avisos.Count)"

if ($bloqueantes.Count -eq 0) {
    Write-Host "Sin hallazgos bloqueantes. $resumen" -ForegroundColor Green
} else {
    Write-Host "La pantalla NO esta terminada. $resumen" -ForegroundColor Red
}

if ($Registrar) {
    $resultado = if ($bloqueantes.Count -eq 0) { 'PASS' } else { 'FAIL' }
    $script = Join-Path $PSScriptRoot 'registro.ps1'
    & $script -Tarea $Tarea -Manual "Auditoria mecanica de UI (scripts/auditar_ui.ps1)" -Resultado $resultado -Notas $resumen
}

if ($bloqueantes.Count -gt 0) { exit 1 }
exit 0
