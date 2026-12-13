# Láminas anatómicas del diagrama clínico

Suelta aquí las ilustraciones reales (PNG con fondo transparente o blanco).
El lienzo las usa automáticamente si existen y, si no, dibuja el respaldo
vectorial.

## Nombre exacto del archivo

    {especie}_{vista}.png

Especies: `perro`, `gato`, `equino`, `bovino`, `conejo`, `ave`

Vistas:

| Vista | Sufijo |
|---|---|
| Lateral izquierda | `lateral_izquierda` |
| Lateral derecha | `lateral_derecha` |
| Frontal | `frontal` |
| Superior | `superior` |

Ejemplos:

    equino_lateral_izquierda.png
    equino_frontal.png
    perro_lateral_izquierda.png
    gato_superior.png

## Requisitos

- **Formato:** PNG (recomendado, admite transparencia) o JPG.
- **Tamaño:** entre 1200 y 2000 px de alto; la app la reduce sola.
- **Fondo:** blanco o transparente (el informe imprime en blanco).
- **Licencia:** debe permitir uso comercial en la app y en los informes PDF.
  Guarda el comprobante de la licencia junto al archivo.

## Qué pasa si falta una

Se usa el respaldo vectorial de esa especie y vista. Nada se rompe.
