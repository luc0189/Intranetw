# UI Contract: Vista previa de impresión del acta

## Entry

- Actor: usuario autenticado en Actas de Entrega.
- Trigger: acción `Imprimir` sobre un acta abierta.
- Result: la ventana Imprimir muestra el documento del acta.

## Display contract

On a modern desktop browser:

- The dialog title remains `Imprimir`.
- The viewer shows the acta, not the message `Browser no es compatible`.
- Logo, NIT, número de acta, fecha, destinatario, ítems, and the three
  signature lines are readable in the preview.
- The dialog stays near full screen.
- A one-item acta fits the visible width without horizontal scrolling.

When the acta is taller than the viewer:

- Vertical scrolling reaches the last item and the signatures.

## Actions contract

| Action | Expected result |
|--------|-----------------|
| Imprimir (page) | Opens the dialog and shows the acta preview |
| Print (viewer) | Starts the current print flow with the official acta layout |
| Export | Produces the acta in the current export formats |
| Close | Hides the viewer and returns to the acta form |
| Repeat Imprimir | Each opening shows the acta, not the compatibility message |

## Session contract

- Valid session: preview is available.
- Expired session: login is shown; acta data is not shown.

## Non-goals

- Changing acta data, numbering, or the printed page layout
- Changing other dialogs on the same page
- Changing print viewers on other pages
