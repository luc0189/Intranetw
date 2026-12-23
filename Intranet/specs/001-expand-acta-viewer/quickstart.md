# Quickstart: Ampliar visualizador de actas de entrega

## Prerequisites

- Intranet publicada o en ejecución en IIS.
- Usuario con acceso a Actas de Entrega.
- Al menos un acta existente, idealmente la 3193 u otra con un ítem.

## Setup

1. Iniciar sesión en la Intranet.
2. Abrir `Vista/Acta_entrega.aspx`.
3. Localizar o abrir un acta de entrega.

No hay comandos de migración ni cambios de base de datos.

## Validation scenarios

### V1. Visor a pantalla casi completa

1. Pulsar `Imprimir`.
2. Confirmar que el visor ocupa al menos el 90% del ancho y del alto visibles.
3. Confirmar que se leen completos logo, NIT, `Acta No.`, fecha, nombre,
   ubicación, área, ítems y las tres firmas.
4. Confirmar que la fecha ya no queda cortada como `2026-12`.

Expected: se cumple [print-viewer.md](./contracts/print-viewer.md) y SC-001 /
SC-002 de [spec.md](./spec.md).

### V2. Acciones del visor

1. Con el visor abierto, usar paginación si el acta tiene más de una página.
2. Exportar o imprimir.
3. Cerrar el visor.

Expected: las acciones responden y se vuelve al formulario del acta sin perder
datos.

### V3. Ventana estrecha

1. Reducir el ancho del navegador.
2. Abrir de nuevo el visor.
3. Desplazarse hasta ver el contenido completo del acta.

Expected: ningún dato queda inaccesible.

### V4. No regresión

1. Abrir y cerrar las otras ventanas de la misma página (nuevo tercero,
   ubicación, área).
2. Confirmar que siguen igual.

Expected: solo cambió el visor de impresión de actas de entrega.

## Rollback

Si el visor publicado falla, restaurar `Vista/Acta_entrega.aspx` a la versión
anterior y volver a publicar. No hay cambio de base de datos que revertir.
