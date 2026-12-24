# Feature Specification: Ajustar vista previa del acta

**Feature Branch**: `002-fit-acta-preview`

**Created**: 2026-12-23

**Status**: Draft

**Input**: User description: "subio los cambios y el reporte tiene scroll dentro de la ventana emergente solo que si se puede reducir un poco o ajustar a tamaño carta internamente anexo imagen"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Ver el acta completa sin desplazamiento horizontal (Priority: P1)

Un usuario autenticado abre el visualizador de impresión de un acta de entrega.
La ventana ya es amplia, pero el documento interno sigue mostrando barras de
desplazamiento horizontal y vertical. En la captura, la fecha `2026-12-16` ya
se lee completa, y aun así el acta no cabe de una vez dentro del visor. El
usuario necesita que la vista previa se reduzca un poco o se ajuste a tamaño
carta dentro de la ventana, para leer el acta sin desplazarla de lado.

**Why this priority**: El visor ampliado ya está publicado. El problema que
queda es que el documento interno sigue desbordado y obliga a usar scroll
para revisar el acta.

**Independent Test**: Abrir un acta de un ítem, lanzar Imprimir y comprobar
que el acta completa, incluidas las tres firmas, se ve sin desplazamiento
horizontal.

**Acceptance Scenarios**:

1. **Given** un usuario autenticado con un acta de un ítem abierta,
   **When** abre el visualizador de impresión en una pantalla de escritorio,
   **Then** el acta se muestra ajustada al ancho visible del visor, sin barra
   de desplazamiento horizontal.
2. **Given** el visualizador abierto con un acta de un ítem,
   **When** el usuario revisa el documento,
   **Then** ve logo, NIT, número de acta, fecha completa, nombre, ubicación,
   área, ítems y las tres firmas sin tener que desplazar el contenido de lado.
3. **Given** el visualizador abierto,
   **When** el acta cabe en el alto disponible después del ajuste,
   **Then** tampoco necesita desplazamiento vertical para leer las firmas.

---

### User Story 2 - Conservar la lectura cuando el acta es más larga (Priority: P2)

Si el acta tiene varios ítems o texto largo, el ajuste de tamaño carta no debe
dejar contenido oculto. El usuario debe poder bajar dentro del visor hasta el
final del documento.

**Why this priority**: Reducir la vista previa no puede volver a cortar actas
altas.

**Independent Test**: Abrir un acta con varios ítems o una observación larga y
comprobar que se puede llegar al final del documento.

**Acceptance Scenarios**:

1. **Given** un acta más alta que el espacio visible del visor,
   **When** el usuario revisa el documento,
   **Then** puede desplazarse en vertical hasta ver el último ítem y las firmas.
2. **Given** el visualizador ajustado,
   **When** el usuario usa paginación, exportación, impresión o cierre,
   **Then** esas acciones siguen disponibles y el cierre devuelve al formulario
   del acta.

---

### User Story 3 - Mantener usable la vista en una ventana menor (Priority: P3)

Si la ventana del navegador es más estrecha, el acta ajustada debe seguir
siendo legible. El usuario puede usar el espacio disponible o el desplazamiento
para ver el contenido completo.

**Why this priority**: El uso principal es escritorio, pero una ventana menor
no debe dejar el acta inaccesible.

**Independent Test**: Reducir el ancho del navegador, abrir el visor y
comprobar que se puede leer el acta completa.

**Acceptance Scenarios**:

1. **Given** una ventana más estrecha que el acta ajustada,
   **When** se abre el visualizador,
   **Then** el usuario puede ver todo el contenido mediante el espacio
   disponible o el desplazamiento.

---

### Edge Cases

- Un acta de un solo ítem en escritorio no debe mostrar desplazamiento
  horizontal.
- Un acta con varios ítems puede necesitar desplazamiento vertical; ese
  desplazamiento debe llegar hasta las firmas.
- Si el acta no carga, el usuario debe ver el aviso actual y poder cerrar el
  visor.
- Cerrar el visualizador no debe borrar el acta ni cambiar sus datos.
- El formato impreso o exportado del acta no forma parte de este ajuste de
  vista previa, salvo que más adelante se pida cambiar el documento oficial.
- Otras ventanas de Actas de Entrega y los visores de otras páginas quedan
  fuera de este cambio.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: El visualizador MUST seguir ocupando la mayor parte del área
  visible, como en la ampliación ya publicada.
- **FR-002**: La vista previa del acta MUST ajustarse dentro del visor a un
  tamaño cercano a carta, de modo que un acta de un ítem quepa a lo ancho sin
  desplazamiento horizontal en escritorio.
- **FR-003**: El usuario MUST ver completos el encabezado, la fecha, los datos
  del receptor, los ítems y las tres firmas de un acta de un ítem sin
  desplazar el documento de lado.
- **FR-004**: Si el acta es más alta que el visor después del ajuste, el
  usuario MUST poder desplazarse en vertical hasta el final del documento.
- **FR-005**: El visualizador MUST conservar paginación, exportación,
  impresión y cierre.
- **FR-006**: El contenido, la numeración y los datos del acta MUST permanecer
  iguales.
- **FR-007**: En una ventana más estrecha, el usuario MUST poder leer el acta
  completa mediante el espacio disponible o el desplazamiento.
- **FR-008**: El acceso al visualizador MUST seguir exigiendo un usuario
  autenticado.

### Key Entities

- **Acta de entrega**: Documento de entrega de activos, con número, fecha,
  receptor, ubicación, área, ítems, observaciones y firmas.
- **Vista previa de impresión**: Representación en pantalla del acta dentro
  del visualizador, antes de imprimir o exportar.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: En escritorio, el 100% de un acta de un ítem, incluidas la fecha
  completa y las tres firmas, se lee sin desplazamiento horizontal.
- **SC-002**: En escritorio, un acta de un ítem se revisa de arriba abajo en
  menos de 30 segundos, sin tener que mover el documento de lado.
- **SC-003**: El 100% de las acciones actuales de imprimir, exportar, paginar
  y cerrar siguen disponibles después del ajuste.
- **SC-004**: En un acta más alta que el visor, el usuario llega a ver el
  100% del contenido bajando dentro de la vista previa.
- **SC-005**: En una ventana estrecha, el usuario puede llegar a ver el 100%
  del contenido del acta.

## Assumptions

- El visor ampliado de la entrega anterior se conserva; este cambio ajusta el
  documento dentro de esa ventana.
- "Reducir un poco" y "tamaño carta" se interpretan como el tamaño de la vista
  previa en pantalla, no como un rediseño del documento impreso.
- El uso principal sigue siendo escritorio, en Actas de Entrega.
- La autenticación, los datos del acta y el cierre actual se mantienen.
- Si más adelante se pide cambiar también el papel de impresión a carta, eso
  será un cambio aparte del formato oficial.
