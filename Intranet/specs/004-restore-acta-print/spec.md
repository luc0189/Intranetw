# Feature Specification: Restaurar impresión del acta

**Feature Branch**: `004-restore-acta-print`

**Created**: 2026-12-28

**Status**: Draft

**Input**: User description: "ahora esta saliendo esto" con captura de Actas de Entrega en la ventana Imprimir, donde el visor muestra "Browser no es compatible" y el mensaje de que se requiere un navegador compatible con estándares.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Ver el acta al imprimir (Priority: P1)

Un usuario autenticado abre un acta de entrega y pulsa Imprimir. La ventana
emergente se abre con el título Imprimir, pero en lugar del documento aparece
el aviso "Browser no es compatible". El usuario está en un navegador moderno
de escritorio. Necesita ver de nuevo la vista previa del acta para revisarla
antes de imprimir o exportar.

**Why this priority**: Sin la vista previa, el flujo de impresión del acta
queda bloqueado. El aviso impide leer el documento, aunque el resto de la
pantalla de actas sí carga.

**Independent Test**: Iniciar sesión, abrir un acta, pulsar Imprimir y
comprobar que se ve el documento del acta y no el aviso de navegador
incompatible.

**Acceptance Scenarios**:

1. **Given** un usuario autenticado con un acta abierta en un navegador
   moderno de escritorio, **When** pulsa Imprimir, **Then** la ventana
   muestra la vista previa del acta y no el aviso "Browser no es compatible".
2. **Given** la ventana Imprimir abierta con un acta visible,
   **When** el usuario revisa el documento, **Then** puede leer el contenido
   del acta, incluidas las firmas, dentro del visor.
3. **Given** la ventana Imprimir abierta con el acta visible,
   **When** el usuario usa imprimir o exportar del visor, **Then** esas
   acciones siguen disponibles como antes del aviso.

---

### User Story 2 - Conservar el visor ampliado y el ajuste a pantalla (Priority: P2)

Cuando el acta vuelva a mostrarse, la ventana de impresión debe seguir
siendo amplia y la vista previa debe seguir ajustándose al espacio visible,
como se pidió en los cambios anteriores del visor. El arreglo del aviso no
debe devolver el visor pequeño ni el acta desbordada con desplazamiento
horizontal.

**Why this priority**: El usuario ya pidió ampliar el visor y ajustar el
acta a la pantalla. Recuperar la vista previa no debe deshacer esos avances.

**Independent Test**: Abrir Imprimir después del arreglo y comprobar que la
ventana sigue amplia y que el acta de un ítem se ve completa sin
desplazamiento horizontal.

**Acceptance Scenarios**:

1. **Given** el visor de impresión funcionando de nuevo,
   **When** el usuario abre Imprimir en escritorio, **Then** la ventana
   ocupa la mayor parte de la pantalla, igual que en el visor ampliado.
2. **Given** un acta de un ítem en el visor restaurado,
   **When** se muestra la vista previa, **Then** el acta cabe a lo ancho
   del visor sin barra de desplazamiento horizontal.

---

### User Story 3 - Seguir usando el resto de Actas de Entrega (Priority: P3)

El arreglo solo debe recuperar la vista previa de impresión. Consultar,
filtrar y abrir actas debe seguir igual. El login y el cierre de sesión
vencida tampoco deben cambiar.

**Why this priority**: El problema está en la ventana Imprimir. El resto
del trabajo diario con actas ya funciona.

**Independent Test**: Abrir Actas de Entrega, consultar un acta y cerrar
la ventana Imprimir; la pantalla principal sigue usable.

**Acceptance Scenarios**:

1. **Given** un usuario autenticado, **When** abre Actas de Entrega y
   consulta un acta, **Then** la pantalla principal responde igual que
   antes del aviso.
2. **Given** la ventana Imprimir abierta, **When** el usuario la cierra,
   **Then** vuelve a la pantalla de actas sin error.

---

### Edge Cases

- Si el usuario abre Imprimir varias veces seguidas, cada apertura debe
  mostrar el acta y no el aviso de navegador incompatible.
- Si el acta tiene varios ítems, el visor debe mostrar el documento; el
  desplazamiento vertical interno se permite cuando el contenido no cabe
  en una sola vista.
- Si la sesión vence mientras la ventana Imprimir está abierta, al
  continuar debe pedirse el login y no mostrarse datos del acta.
- Otras pantallas de reportes que muestren el mismo aviso de navegador
  incompatible quedan fuera de este alcance, salvo que se confirme el
  mismo fallo en ellas.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: El sistema MUST mostrar la vista previa del acta al pulsar
  Imprimir en Actas de Entrega, usando un navegador moderno de escritorio.
- **FR-002**: El sistema MUST NOT mostrar el aviso "Browser no es
  compatible" en esa ventana de impresión cuando el navegador es moderno.
- **FR-003**: El usuario MUST poder revisar el acta completa en la vista
  previa, incluidas las firmas.
- **FR-004**: El visor MUST conservar las acciones de imprimir y exportar
  que ya tenía.
- **FR-005**: La ventana de impresión MUST seguir siendo amplia y la vista
  previa MUST seguir ajustándose al ancho visible en un acta de un ítem.
- **FR-006**: Consultar y abrir actas MUST seguir funcionando igual.
- **FR-007**: El diseño oficial de impresión del acta MUST permanecer sin
  cambios de contenido, orden o firmas.
- **FR-008**: El acceso a Actas de Entrega MUST seguir exigiendo sesión
  válida; si la sesión venció, MUST mostrarse el login.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: En 10 aperturas seguidas de Imprimir sobre un acta, las 10
  muestran el documento y ninguna muestra "Browser no es compatible".
- **SC-002**: Un usuario autenticado puede abrir la vista previa del acta
  en menos de 10 segundos desde que pulsa Imprimir, en la red interna
  habitual.
- **SC-003**: En un acta de un ítem, el 100% del ancho del documento se ve
  sin desplazamiento horizontal en escritorio.
- **SC-004**: El usuario puede completar el flujo abrir acta → Imprimir →
  ver vista previa → cerrar, sin recargar la aplicación ni cambiar de
  navegador.

## Assumptions

- El aviso ocurre en Actas de Entrega, en la ventana Imprimir, según la
  captura aportada.
- Los usuarios trabajan con navegadores modernos de escritorio, como el
  de la captura.
- El visor ampliado y el ajuste a pantalla de los cambios anteriores
  siguen siendo el comportamiento deseado una vez que el acta vuelva a
  verse.
- El formato oficial de impresión del acta no forma parte de este cambio.
- Otras pantallas de reportes no se modifican en esta entrega, salvo
  confirmación posterior del mismo aviso.
