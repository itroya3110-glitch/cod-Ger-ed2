# Tema visual — contrato de estilo (`T-TEMA`)

> **Plantilla.** Se cierra **después** del contrato de datos y **antes** de `T-UI` y de maquetar la primera pantalla.  
> Regla: `.cursor/rules/23-tema-visual.mdc`. Fichas de pantalla: `docs/ACTOR_UX_UI.md` §E. Puerta DONE: `docs/RECETA_MENOS_REWORK.md`.

Lo que hace que una app se vea bien no son las pantallas dibujadas una por una: es el **tema**. Un color semilla bien elegido, una escala tipográfica, una escala de espaciado y los estilos de componente definidos **una vez** dan veinte pantallas coherentes. Sin eso, cada pantalla sale ligeramente distinta y el resultado se percibe como hecho a pedazos, por muy bonito que fuera el mockup.

Por eso esto es una puerta y no un gusto: se responde, se implementa el tema, se ve en una galería de componentes y recién entonces se maqueta.

## Cómo se usa este cuestionario

- El agente **pregunta**; no inventa marca, colores ni tipografía. Si el dueño no tiene preferencia, el agente **propone una opción con motivo** y la deja anotada como decisión, no como suposición.
- No se responden las 40 preguntas siempre. Se responde **§A y §B** completos y, de ahí, solo lo que aplique al tipo de app. Lo que no aplique va `N/A` con motivo.
- Toda respuesta que no cambie ninguna decisión sobra: se borra.

### Qué cambia según el tipo de app

| Tipo | Lo que manda | Preguntas que se vuelven críticas |
|---|---|---|
| Campo / operación (repartidor, bodega, obra) | legibilidad al sol y tap con prisa o con guantes | §A1, §A2, §E2, §E3, §I2 |
| Interna de oficina / escritorio | densidad de información y velocidad de lectura | §E1, §F2, §D3 |
| Cara al cliente final | identidad de marca y primera impresión | §B, §C1, §G1, §H2 |
| Kiosco / pantalla fija | tamaño a distancia y no depender del color | §D3, §I1, §I3 |
| Par cliente + ops | que **se note** que son dos apps de la misma familia, con roles distintos | §C3, §F1, §H1 |

---

## §A. Contexto real de uso (se pregunta primero)

Manda sobre el gusto. Un tema precioso que no se lee bajo el sol es un tema fallido.

| # | Pregunta | Por qué se pregunta |
|---|---|---|
| A1 | ¿Dónde se usa: interior, exterior, luz directa, poca luz, vehículo? | Decide contraste mínimo y si el modo oscuro es cortesía o necesidad |
| A2 | ¿Cómo se sostiene el dispositivo: una mano, dos, con guantes, apoyado? | Decide tamaño de tap y si las acciones van abajo (alcance del pulgar) |
| A3 | ¿Cuánto dura una sesión típica: segundos, minutos, toda la jornada? | Jornada larga → menos saturación, menos animación, más descanso visual |
| A4 | ¿Con prisa o con calma? ¿Hay ruido o interrupciones? | Con prisa: un primario evidente, cero decoración compitiendo |
| A5 | ¿Qué edad y familiaridad tecnológica tiene quien la usa? | Decide tamaño base de texto e iconos con etiqueta sí o no |
| A6 | ¿Dispositivos reales del perfil (gama, tamaño de pantalla)? | Una gama baja de 5" no aguanta la densidad de una tablet |

## §B. Identidad y marca

| # | Pregunta | Por qué se pregunta |
|---|---|---|
| B1 | ¿Existe marca? ¿Hay logo, colores corporativos, manual de marca? ¿Dónde están los archivos? | Si existe, el tema **se deriva** de ella; si no, se propone y se cierra aquí |
| B2 | ¿Alguna app o web que te guste, y **qué** te gusta de ella? | "Me gusta esta" sin el qué no sirve: hay que sacar el atributo (limpia, densa, colorida, seria) |
| B3 | ¿Alguna que no te guste? ¿Por qué? | Los rechazos delimitan más rápido que los gustos |
| B4 | Tres adjetivos para la app: ¿seria, cercana, técnica, alegre, sobria, potente? | Es el criterio para decidir empates después; sin esto se discute por gusto |
| B5 | ¿Debe parecerse a Android estándar (Material) o tener un look propio? | Material = rápido y familiar; look propio = más horas y más riesgo |
| B6 | Si hay par cliente + ops: ¿misma identidad con acento distinto, o dos identidades? | Evita que el cliente sienta que usa una herramienta interna |

## §C. Color

| # | Pregunta | Por qué se pregunta |
|---|---|---|
| C1 | Color principal (semilla). Si hay marca, ¿su color funciona como semilla o solo como acento? | En Material 3 casi todo se deriva de la semilla; un rojo corporativo como semilla tiñe toda la app de alarma |
| C2 | ¿Colores de estado ya definidos por el negocio? (pendiente/en curso/entregado/cancelado) | Deben coincidir con los estados del **contrato de datos**, no inventarse en la UI |
| C3 | ¿Acento distinto por app o por rol (cliente vs ops)? | Ayuda a saber "en qué app estoy" sin leer |
| C4 | ¿Hay algún color prohibido o con significado en el negocio? | En muchos sectores el rojo o el amarillo ya significan algo |
| C5 | ¿Alguien del equipo tiene dificultad para distinguir colores? | Si sí, el color deja de ser el único portador de significado (§I3) |

## §D. Tipografía

| # | Pregunta | Por qué se pregunta |
|---|---|---|
| D1 | ¿Fuente de marca, fuente del sistema o una de catálogo? | Fuente propia = peso en el APK y licencia; sistema = cero coste y siempre legible |
| D2 | ¿El idioma lleva acentos, ñ, o se usan otros alfabetos? | Hay fuentes bonitas con acentos mal resueltos o sin cobertura |
| D3 | ¿Qué se lee más: números (cantidades, importes, códigos) o texto? | Con números conviene fuente con cifras tabulares; si no, las columnas bailan |
| D4 | ¿Tamaño base cómodo o compacto? ¿Hay usuarios con vista cansada? | Define la escala; subirla después descuadra todas las pantallas |
| D5 | ¿Cuántos niveles de jerarquía hacen falta de verdad? | Tres o cuatro bastan; más estilos = menos coherencia |

## §E. Forma, densidad y espaciado

| # | Pregunta | Por qué se pregunta |
|---|---|---|
| E1 | ¿Se prioriza ver **mucho** de un vistazo o ver **poco y claro**? | Es la decisión de densidad; afecta alto de fila, márgenes y tamaño de tarjeta |
| E2 | ¿Esquinas redondeadas suaves, muy redondeadas o rectas? | Un solo radio base da coherencia; mezclar radios es el defecto visual más común |
| E3 | Tamaño mínimo de zona tocable (¿guantes? ¿prisa?) | Por debajo de 48 dp se falla el tap; con guantes, más |
| E4 | ¿Tarjetas con sombra, con borde, o superficies planas? | Define elevación y separación; mezclar las tres ensucia |
| E5 | ¿Listas largas con scroll o paginación por bloques? | Cambia el patrón de pantalla, no solo el estilo |

## §F. Componentes y navegación

| # | Pregunta | Por qué se pregunta |
|---|---|---|
| F1 | Navegación principal: barra inferior, menú lateral, pestañas o rail | Depende del número de destinos por rol (matriz `puedeAbrir`) |
| F2 | ¿La acción principal va en botón fijo abajo, en la barra, o flotante? | Un solo primario por pantalla; dónde vive se decide una vez, no por pantalla |
| F3 | Campos de formulario: rellenos o con contorno | Es un estilo global; mezclarlos delata la app hecha por partes |
| F4 | ¿Cómo se confirma lo destructivo: diálogo, deslizar, escribir para confirmar? | El borrado accidental es el soporte más caro |
| F5 | ¿Cómo se avisa lo que pasó: mensaje emergente, banner, pantalla? | Define el patrón de feedback; el copy sale del contrato de datos |

## §G. Movimiento y animación

| # | Pregunta | Por qué se pregunta |
|---|---|---|
| G1 | ¿La app debe sentirse **viva** o **inmediata y seca**? | En operación, la animación estorba; cara al cliente, vende |
| G2 | Transición entre pantallas: estándar de la plataforma, deslizar, o sin transición | Se define una vez; transiciones distintas por pantalla marean |
| G3 | Mientras carga: ¿esqueleto del contenido, indicador simple, o nada si es rápido? | El esqueleto se percibe más rápido; el indicador eterno se percibe como colgado |
| G4 | ¿Hay algún momento que merezca celebración (pedido enviado, tarea cerrada)? | Una sola animación con significado vale más que veinte decorativas |
| G5 | ¿Se respeta "reducir movimiento" del sistema? | Accesibilidad real; hay gente a la que el movimiento le marea |
| G6 | ¿Vibración o sonido al confirmar? | En campo con ruido, el háptico informa mejor que un mensaje |

Presupuesto de movimiento por defecto: **transiciones cortas (150–250 ms), una sola animación con significado, cero animación decorativa en listas**. Si el dueño pide más, se anota como decisión.

## §H. Iconografía e imágenes

| # | Pregunta | Por qué se pregunta |
|---|---|---|
| H1 | ¿Iconos del set estándar o set propio? ¿Con etiqueta de texto? | Icono solo, sin etiqueta, se malinterpreta salvo que sea universal |
| H2 | ¿Hay fotos, ilustraciones, o ninguna? ¿Quién las provee? | Sin respuesta aquí aparecen imágenes de relleno que luego hay que quitar |
| H3 | ¿Qué se muestra cuando no hay datos ni imagen? | Los estados vacíos son la mitad de la percepción de calidad |
| H4 | Logo e icono de la app: ¿existen en los tamaños que pide la plataforma? | Es un bloqueo típico el día de publicar |

## §I. Accesibilidad y honestidad visual

| # | Pregunta | Por qué se pregunta |
|---|---|---|
| I1 | ¿Contraste mínimo AA en texto y en acciones? | Es lo que hace legible al sol, no solo lo que hace inclusiva la app |
| I2 | ¿La app aguanta el texto agrandado del sistema sin romperse? | Mucha gente lo lleva activado y nadie lo prueba |
| I3 | ¿Ningún estado se distingue **solo** por color? | Con icono o texto además del color, el daltonismo deja de importar |
| I4 | Si hay web/escritorio: ¿navegación por teclado y foco visible? | En web es obligatorio y se olvida siempre |

## §J. Modo claro / oscuro

| # | Pregunta | Por qué se pregunta |
|---|---|---|
| J1 | ¿Claro, oscuro o ambos siguiendo el sistema? | Ambos cuesta poco si se decide al principio y mucho si se añade al final |
| J2 | Si hay ambos: ¿el oscuro es prioridad real o cortesía? | Si es prioridad, se audita en oscuro también, pantalla por pantalla |

---

## Ficha del tema (resultado)

Esto es lo que queda escrito y lo que el código debe reflejar. Sin esta tabla llena, `T-TEMA` no está cerrada.

| Token | Valor | Nota |
|---|---|---|
| Color semilla | _(pendiente)_ | de marca o propuesto |
| Esquema | ☐ Claro · ☐ Oscuro · ☐ Ambos (sistema) | |
| Colores de estado | _(pendiente)_ | 1:1 con los estados de `CONTRATO_DATOS.md` §C |
| Familia tipográfica | _(pendiente)_ | sistema / catálogo / marca (+ licencia) |
| Escala tipográfica | _(pendiente)_ | niveles que se usan de verdad |
| Tamaño base de texto | _(pendiente)_ | |
| Radio base | _(pendiente)_ | uno solo; excepciones justificadas |
| Escala de espaciado | _(pendiente — p. ej. 4/8/12/16/24)_ | |
| Densidad | ☐ Cómoda · ☐ Estándar · ☐ Compacta | de §E1 |
| Zona tocable mínima | _(pendiente — ≥ 48 dp)_ | |
| Elevación / separación | ☐ Sombra · ☐ Borde · ☐ Plano | una sola |
| Navegación principal | _(pendiente)_ | de §F1 |
| Estilo de campo | ☐ Relleno · ☐ Contorno | |
| Duración de transición | _(pendiente — 150–250 ms)_ | |
| Animación con significado | _(pendiente o «ninguna»)_ | de §G4 |
| Set de iconos | _(pendiente)_ | ¿con etiqueta? |
| Decisiones abiertas | _(pendiente)_ | con dueño y fecha |

## Cómo se implementa

1. Generar el esquema desde la semilla (Material Theme Builder de Material 3 exporta el `ColorScheme` de Flutter; `ColorScheme.fromSeed` sirve igual para arrancar).
2. Un solo archivo de tema (p. ej. `lib/tema/tema.dart`) con `ColorScheme`, `TextTheme`, `VisualDensity` y los `*ThemeData` de los componentes que se usan: botones, campos, tarjetas, `AppBar`, `ListTile`, diálogos, `SnackBar`.
3. Las pantallas **no** definen color, tamaño ni radio: los leen del tema (`Theme.of(context)`). Un color cableado en una pantalla es deuda visual que aparece al primer cambio de marca — lo marca `scripts/auditar_ui.ps1`.
4. Espaciado y radios como constantes con nombre, no números sueltos repartidos por el código.
5. Si hay par cliente + ops: **un solo tema compartido** con el acento por app, no dos temas copiados que se separan con el tiempo.

## Galería de componentes (la evidencia de esta puerta)

Una pantalla de muestra, solo en desarrollo, que pinta con el tema: títulos de cada nivel, botón primario/secundario/deshabilitado, campo normal/con error, tarjeta, fila de lista, chip de cada estado del contrato, mensaje emergente, diálogo destructivo, estado vacío, carga y error.

Sirve para tres cosas: ver el tema completo en el dispositivo real **antes** de maquetar nada, enseñárselo al dueño en dos minutos, y volver a ella cuando algo "se vea raro". Se audita en el dispositivo del perfil (regla `09`), no en el editor.

## Cierre de `T-TEMA`

- [ ] §A y §B respondidos; el resto según tipo de app, con `N/A` + motivo donde no aplique.
- [ ] Ficha del tema completa (sin `_(pendiente)_` en color, tipografía, radio, densidad y navegación).
- [ ] Colores de estado **1:1** con `docs/CONTRATO_DATOS.md` §C y con el copy de cada app.
- [ ] Tema implementado en un solo archivo; ninguna pantalla define color/tamaño/radio por su cuenta.
- [ ] Galería de componentes vista **en el dispositivo del perfil** y aprobada por el dueño.
- [ ] Contraste AA verificado en texto y acciones; ningún estado distinguible solo por color.
- [ ] Texto agrandado del sistema probado en la galería sin romper.
- [ ] Fila PASS en `docs/evidencias/REGISTRO.md`.

Sin este cierre no se maqueta la primera pantalla: cambiar el tema después obliga a repasar todas (**1.10**, **4.10**).
