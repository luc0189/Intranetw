# Quickstart: Ajustar vista previa del acta

## Prerequisites

- Intranet publicada en IIS, con el visor ampliado ya disponible.
- Usuario con acceso a Actas de Entrega.
- Un acta de un ítem, idealmente la 3193.
- Si existe, un acta con varios ítems para la prueba de desplazamiento vertical.

## Setup

1. Iniciar sesión en la Intranet.
2. Abrir `Vista/Acta_entrega.aspx`.
3. Localizar o abrir un acta de entrega.

No hay comandos de migración ni cambios de base de datos.

## Validation scenarios

### V1. Acta de un ítem sin scroll horizontal

1. Pulsar `Imprimir`.
2. Confirmar que el visor sigue ocupando la mayor parte de la pantalla.
3. Confirmar que no aparece barra de desplazamiento horizontal.
4. Confirmar que se leen logo, NIT, `Acta No.`, fecha completa, nombre,
   ubicación, área, ítems y las tres firmas.
5. Si el acta cabe a lo alto, confirmar que las firmas se ven sin bajar.

Expected: se cumple [print-preview.md](./contracts/print-preview.md) y SC-001 /
SC-002 de [spec.md](./spec.md).

### V2. Acta más alta y acciones del visor

1. Abrir un acta con varios ítems o texto largo, si existe.
2. Bajar dentro del visor hasta el final del documento.
3. Usar paginación si hay más de una página.
4. Exportar o imprimir.
5. Cerrar el visor.

Expected: se llega al final del acta, las acciones responden y se vuelve al
formulario sin perder datos.

### V3. Ventana estrecha

1. Reducir el ancho del navegador.
2. Abrir de nuevo el visor.
3. Desplazarse hasta ver el contenido completo del acta.

Expected: ningún dato queda inaccesible.

### V4. No regresión

1. Abrir y cerrar las otras ventanas de la misma página.
2. Confirmar que el formato impreso o exportado sigue siendo el acta actual.

Expected: solo cambió el ajuste interno de la vista previa.

## Rollback

Si la vista publicada falla, restaurar `Vista/Acta_entrega.aspx` a la versión
anterior y volver a publicar esa página. No hay cambio de base de datos que
revertir.
