# Research: Ampliar visualizador de actas de entrega

## 1. Causa del recorte actual

**Decision**: Tratar el problema como de presentación del visor, no de datos ni
del formato impreso.

**Rationale**: En `Vista/Acta_entrega.aspx` el visor vive dentro de un modal
Bootstrap `modal-lg`. Esa clase limita el ancho del diálogo (alrededor de
800px). El reporte `actas.rdlc` está definido en A4 (`PageWidth` 21cm) y el
`ReportViewer` solo declara `Width="100%"` sin alto. El resultado visible es el
de la captura: la fecha queda cortada (`2026-12`) y el acta no usa la pantalla.

**Alternatives considered**:
- Rediseñar `actas.rdlc` para hacerlo más estrecho: rechazado; cambiaría el
  formato impreso, fuera de alcance.
- Abrir el reporte en una página nueva: rechazado; el flujo actual abre y
  cierra el visor sobre la misma pantalla de actas.

## 2. Tamaño del visor

**Decision**: Convertir solo el diálogo de impresión de Actas de Entrega en un
visor casi a pantalla completa, con al menos 90% del ancho y 90% del alto
visibles.

**Rationale**: Cumple SC-002 y deja espacio para el título `Imprimir` y el
cierre. El resto de modales de la misma página (`Nuevotercero`, ubicaciones,
área) no se tocan.

**Alternatives considered**:
- Subir de `modal-lg` a `modal-xl`: insuficiente; `modal-xl` sigue sin ocupar
  el 90% de la pantalla.
- Cambiar la clase global `modalprint`: rechazado; esa clase también aparece
  en `Baja_Activos.aspx`, `List_Novedades.aspx`, `Acta_ent.aspx`,
  `act_Mant.aspx` y `JobDelivery.aspx`. El alcance es solo actas de entrega.

## 3. Lectura completa del acta

**Decision**: Hacer que el cuerpo del visor use el alto restante, con
desplazamiento vertical, y que el `ReportViewer` ocupe el 100% del ancho del
cuerpo. En ventanas estrechas, permitir desplazamiento horizontal si el acta
aún no cabe.

**Rationale**: FR-002, FR-003 y FR-007 piden ver el acta completa. El zoom
actual está oculto (`ShowZoomControl="False"`); no es obligatorio reactivarlo
si el documento cabe a lo ancho. El desplazamiento cubre actas altas o
ventanas estrechas.

**Alternatives considered**:
- Reactivar solo el zoom: no garantiza el 90% de pantalla ni evita el recorte
  del modal.
- `SizeToReportContent="true"` como único cambio: puede agrandar el control,
  pero el modal `modal-lg` seguiría recortando el ancho.

## 4. Acciones existentes

**Decision**: Conservar paginación, exportación, impresión y el cierre actual
(`btncerrarimprime` oculta el panel `Imprime`).

**Rationale**: FR-004 y FR-005. No hay cambio de datos, sesión ni reporte.

**Alternatives considered**:
- Sustituir el `ReportViewer` por HTML: rechazado; rompería impresión y
  exportación actuales.

## 5. Estilos

**Decision**: Añadir estilos locales en `Vista/Acta_entrega.aspx`, aplicados
solo al modal de impresión de esa página.

**Rationale**: No existe una regla CSS `.modalprint` en el proyecto. Un estilo
local evita efectos en otras pantallas y mantiene el layout AdminLTE.

**Alternatives considered**:
- Editar `dist/css/adminlte.min.css`: rechazado; es un archivo de plantilla
  compartido y se pisa en actualizaciones.
- Cambiar `publish_web` únicamente: rechazado por la constitución; el origen
  debe quedar en la página del proyecto.

## 6. Verificación

**Decision**: Validación manual en el sitio en ejecución: login, abrir un acta,
imprimir, revisar ancho/alto, fecha completa, firmas, exportar/imprimir y
cerrar.

**Rationale**: El proyecto no tiene suite automatizada de UI. La constitución
pide verificar login y las pantallas afectadas.

**Alternatives considered**:
- Añadir Playwright en esta feature: fuera de alcance; no hay arnés de UI
  existente.
