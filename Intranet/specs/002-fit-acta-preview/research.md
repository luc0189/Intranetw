# Research: Ajustar vista previa del acta

## 1. Causa del desplazamiento interno

**Decision**: Tratar el problema como de escala de la vista previa, no de datos
ni del formato impreso.

**Rationale**: La ampliación anterior ya publicó un visor casi a pantalla
completa. En la captura del acta 3193 la fecha `2026-12-16` se lee completa,
pero el `ReportViewer` sigue en zoom `100%` y muestra barras horizontal y
vertical. El reporte `actas.rdlc` está definido en A4 (`21cm` x `29.7cm`). A
escala 100% esa página no cabe entera en el área útil del visor, aunque la
ventana sea grande.

**Alternatives considered**:
- Encoger otra vez la ventana emergente: rechazado; volvería el recorte
  horizontal que ya se corrigió.
- Cambiar `actas.rdlc` a tamaño carta: rechazado en esta feature; alteraría
  el documento impreso y la spec limita el ajuste a la vista previa.

## 2. Ajuste a tamaño carta en pantalla

**Decision**: Conservar el visor amplio y hacer que la vista previa se ajuste
al área interna, con un tamaño de lectura cercano a una hoja carta. El
`ReportViewer` debe abrir en un modo de zoom que muestre la página completa
cuando el acta cabe, y el ancho completo cuando solo sobre el alto.

**Rationale**: FR-002 y SC-001 piden que un acta de un ítem se lea sin
desplazamiento horizontal. Si después del ajuste también cabe a lo alto, las
firmas deben verse sin bajar. El zoom manual puede permanecer disponible.

**Alternatives considered**:
- Dejar el zoom en 100% y pedir al usuario que baje el porcentaje: rechazado;
  la captura muestra que el valor actual no cabe.
- Solo `PageWidth`: elimina el scroll horizontal, pero un acta de una página
  puede seguir necesitando scroll vertical. Se usa si `FullPage` deja el
  texto demasiado pequeño en la verificación.
- CSS `transform: scale(...)` sobre el visor: rechazado como primer enfoque;
  el control ya tiene modos de zoom de página y conserva imprimir/exportar.

## 3. Actas más altas y ventanas estrechas

**Decision**: Si el acta no cabe a lo alto después del ajuste, conservar el
desplazamiento vertical dentro del visor. En ventanas estrechas, permitir
desplazamiento si el documento ajustado aún no cabe.

**Rationale**: FR-004 y FR-007. Reducir la vista no puede ocultar ítems ni
firmas.

**Alternatives considered**:
- Forzar siempre la página completa aunque el texto quede ilegible:
  rechazado; la lectura del acta es el objetivo.

## 4. Acciones y formato oficial

**Decision**: No cambiar `actas.rdlc`, datos, sesión ni el cierre actual.
Paginación, exportación, impresión y cierre siguen en el mismo visor.

**Rationale**: FR-005 y FR-006. El papel de impresión sigue siendo el del
reporte actual.

**Alternatives considered**:
- Cambiar también la impresión a carta: fuera de alcance; la spec lo deja
  como un pedido posterior.

## 5. Alcance de archivos y despliegue

**Decision**: El cambio vive en `Vista/Acta_entrega.aspx`. El code-behind solo
se toca si el modo de zoom no puede declararse en el control. No editar
`publish_web` como único origen. En el servidor, si no hay compilador, un
cambio solo de página puede copiarse como `.aspx`.

**Rationale**: Constitución: cambio local y reversible. El servidor ya tiene
el clon Git, pero la compilación de `Intranet.dll` sigue dependiendo de
Build Tools.

**Alternatives considered**:
- Ajustar el visor global de otras páginas: rechazado; el alcance es Actas
  de Entrega.

## 6. Verificación

**Decision**: Validar en el sitio publicado: login, abrir el acta 3193 u otra
de un ítem, imprimir, confirmar que no hay scroll horizontal y que se ven las
firmas. Luego probar un acta más larga, cierre y una ventana estrecha.

**Rationale**: No hay suite automatizada de UI. La constitución pide verificar
login y la pantalla afectada.

**Alternatives considered**:
- Dar por cerrado el cambio solo con la captura anterior: rechazado; hay que
  ver el visor después del ajuste.
