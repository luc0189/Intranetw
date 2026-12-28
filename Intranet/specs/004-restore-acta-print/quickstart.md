# Quickstart: Restaurar impresión del acta

## Prerequisites

- Intranet publicada en IIS.
- Usuario con acceso a Actas de Entrega.
- Un acta de un ítem.
- Navegador moderno de escritorio, el mismo tipo usado en la captura.
- Los archivos `Vista/Main.Master` y `Vista/Acta_entrega.aspx` ya copiados
  al sitio, y el grupo `intranet_` reciclado.

## Setup

1. Iniciar sesión en la Intranet.
2. Abrir `Vista/Acta_entrega.aspx`.
3. Localizar o abrir un acta de entrega.

No hay migración ni cambios de base de datos.

Publicación de este cambio, en el servidor:

1. Copiar `Vista\Main.Master` a `C:\inetpub\wwwroot\publish_web\Vista\Main.Master`.
2. Copiar `Vista\Acta_entrega.aspx` a `C:\inetpub\wwwroot\publish_web\Vista\Acta_entrega.aspx`.
3. Reciclar el grupo `intranet_`.

## Validation scenarios

### V1. El acta se ve al imprimir

1. Pulsar `Imprimir`.
2. Confirmar que la ventana abre con el título Imprimir.
3. Confirmar que **no** aparece `Browser no es compatible`.
4. Confirmar que se ve el documento del acta, incluidas las firmas.

Expected: se cumple [print-preview.md](./contracts/print-preview.md) y
SC-001 / SC-002 de [spec.md](./spec.md).

### V2. Visor amplio, ajuste y acciones

1. Confirmar que la ventana sigue ocupando la mayor parte de la pantalla.
2. En un acta de un ítem, confirmar que no hay desplazamiento horizontal.
3. Usar imprimir o exportar del visor.
4. Cerrar la ventana y confirmar que se vuelve al acta.

Expected: FR-004, FR-005 y SC-003 / SC-004.

### V3. Aperturas repetidas y sesión

1. Abrir y cerrar Imprimir varias veces sobre la misma acta.
2. Confirmar que cada apertura muestra el acta.
3. Con sesión vencida, intentar abrir Actas de Entrega o continuar; debe
   pedirse el login.

Expected: el aviso no reaparece y la sesión vencida sigue yendo al login.

## Rollback

1. Restaurar en IIS las copias anteriores de `Vista\Main.Master` y
   `Vista\Acta_entrega.aspx`.
2. Reciclar `intranet_`.
3. Confirmar que Actas de Entrega vuelve a abrir.
