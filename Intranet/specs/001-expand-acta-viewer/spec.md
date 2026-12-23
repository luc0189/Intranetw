# Feature Specification: Ampliar visualizador de actas de entrega

**Feature Branch**: `001-expand-acta-viewer`

**Created**: 2026-12-23

**Status**: Draft

**Input**: User description: "el visualizador de las actas de entrega aparece desbordado podemos organizar esta vista para que ocupe mas pantalla y de esta manera se refleje mejor las actas de entrega"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Ver el acta completa en pantalla (Priority: P1)

Un usuario autenticado abre un acta de entrega para imprimirla o revisarla.
Hoy el visualizador queda recortado: el documento no cabe a lo ancho, la fecha
aparece incompleta y hay que desplazarse para leer el acta. El usuario necesita
que el visualizador ocupe más pantalla para ver el acta de entrega completa y
legible.

**Why this priority**: Es el problema reportado. Si el acta no se ve completa,
la revisión y la impresión pierden valor.

**Independent Test**: Abrir un acta existente, lanzar la vista de impresión y
comprobar que encabezado, datos del receptor, ítems y firmas se leen sin
recorte horizontal.

**Acceptance Scenarios**:

1. **Given** un usuario autenticado en Actas de Entrega con un acta abierta,
   **When** abre el visualizador de impresión, **Then** el visualizador ocupa
   la mayor parte del área visible de la pantalla.
2. **Given** el visualizador abierto con un acta de un ítem, **When** el
   usuario revisa el documento, **Then** ve completos el logo, el NIT, el
   número de acta, la fecha, el nombre, la ubicación, el área, la tabla de
   ítems y las tres firmas, sin que el borde derecho corte el contenido.
3. **Given** el visualizador abierto, **When** el acta es más alta que el
   espacio disponible, **Then** el usuario puede desplazarse en vertical
   dentro del visualizador hasta ver las firmas.

---

### User Story 2 - Conservar las acciones del visualizador (Priority: P2)

Mientras revisa el acta ampliada, el usuario sigue necesitando pasar páginas,
exportar, imprimir y cerrar el visualizador para volver al formulario del acta.

**Why this priority**: Ampliar la vista no debe quitar las acciones que ya
existen para imprimir o salir.

**Independent Test**: Con el visualizador ampliado, usar paginación, impresión
o exportación y cerrar; el usuario vuelve al acta sin perder el contexto.

**Acceptance Scenarios**:

1. **Given** el visualizador ampliado, **When** el usuario usa imprimir o
   exportar, **Then** esas acciones siguen disponibles y producen el acta.
2. **Given** el visualizador ampliado, **When** el usuario lo cierra, **Then**
   vuelve a la pantalla del acta de entrega.
3. **Given** un acta de varias páginas, **When** el usuario cambia de página,
   **Then** el visualizador muestra la página elegida dentro del área ampliada.

---

### User Story 3 - Mantener usable la vista en pantallas menores (Priority: P3)

Si el usuario abre el visualizador en una ventana o pantalla más estrecha, el
acta debe seguir siendo consultable: el visualizador se adapta al espacio
disponible y no deja el documento cortado sin forma de leerlo.

**Why this priority**: El uso principal es escritorio, pero un recorte en
ventanas menores repetiría el problema actual.

**Independent Test**: Reducir el ancho de la ventana, abrir el visualizador y
comprobar que el acta se puede leer completa mediante el espacio disponible o
desplazamiento.

**Acceptance Scenarios**:

1. **Given** una ventana más estrecha que el acta, **When** se abre el
   visualizador, **Then** el usuario puede ver el contenido completo del acta
   sin que quede inaccesible fuera del área visible.

---

### Edge Cases

- Un acta con varios ítems o texto largo de observación debe seguir leyéndose
  completa dentro del visualizador.
- Un acta de más de una página debe conservar la paginación dentro de la vista
  ampliada.
- Si el acta no carga, el usuario debe ver el aviso de error actual y poder
  cerrar el visualizador.
- Cerrar el visualizador no debe borrar el acta ni cambiar sus datos.
- El resto de ventanas de Actas de Entrega, como nuevo tercero o ubicaciones,
  no forman parte de este cambio.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: El sistema MUST mostrar el visualizador de impresión de actas de
  entrega usando la mayor parte del área visible de la pantalla.
- **FR-002**: El sistema MUST presentar el acta completa a lo ancho, incluyendo
  número de acta, fecha, datos del receptor, ítems y firmas, sin recorte
  horizontal del contenido.
- **FR-003**: El usuario MUST poder desplazarse en vertical dentro del
  visualizador cuando el acta sea más alta que el espacio disponible.
- **FR-004**: El visualizador MUST conservar las acciones actuales de
  paginación, exportación, impresión y cierre.
- **FR-005**: Al cerrar el visualizador, el sistema MUST devolver al usuario a
  la pantalla del acta de entrega.
- **FR-006**: El contenido, numeración y datos del acta MUST permanecer iguales;
  este cambio solo altera la presentación del visualizador.
- **FR-007**: En ventanas más estrechas, el sistema MUST permitir leer el acta
  completa sin dejar contenido inaccesible.
- **FR-008**: El acceso al visualizador MUST seguir exigiendo un usuario
  autenticado, igual que la pantalla actual de actas.

### Key Entities

- **Acta de entrega**: Documento de entrega de activos, con número, fecha,
  receptor, ubicación, área, ítems, observaciones y firmas.
- **Visualizador de impresión**: Vista superpuesta desde la que el usuario
  revisa, exporta o imprime el acta.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: En una pantalla de escritorio habitual, el 100% de los campos
  visibles del acta de un ítem, incluida la fecha completa, se leen sin
  recorte horizontal.
- **SC-002**: El visualizador ocupa al menos el 90% del ancho y el 90% del alto
  del área visible de la pantalla.
- **SC-003**: Un usuario puede abrir el visualizador, revisar el acta completa
  y cerrarlo en menos de 1 minuto.
- **SC-004**: El 100% de las acciones actuales de imprimir, exportar, paginar y
  cerrar siguen disponibles después del cambio.
- **SC-005**: En una ventana estrecha, el usuario puede llegar a ver el 100%
  del contenido del acta mediante el espacio disponible o el desplazamiento.

## Assumptions

- El uso principal es escritorio, en la pantalla actual de Actas de Entrega.
- El formato impreso del acta no cambia; solo mejora la vista previa en
  pantalla.
- No se rediseñan el formulario de captura, la búsqueda de actas ni otras
  ventanas de la misma página.
- La autenticación y los permisos actuales se mantienen.
- Los usuarios ya conocen el botón Imprimir y el cierre del visualizador.
