# UI Contract: Visualizador de impresión de actas de entrega

## Entry

- Actor: usuario autenticado en Actas de Entrega.
- Trigger: acción `Imprimir` sobre un acta abierta.
- Result: se muestra el visualizador superpuesto con el acta.

## Layout contract

On a typical desktop viewport:

- The viewer occupies at least 90% of visible width and 90% of visible height.
- Title `Imprimir` and the close control remain visible.
- The full acta width is readable, including the complete date.
- If the acta is taller than the viewer body, the body scrolls vertically.

On a narrower window:

- The viewer adapts to the available space.
- The user can still reach 100% of the acta content by scrolling if needed.

## Actions contract

These actions remain available and keep their current meaning:

| Action | Expected result |
|--------|-----------------|
| Paginate | Shows the selected acta page inside the viewer |
| Export | Produces the acta in the current export formats |
| Print | Starts the current print flow |
| Close | Hides the viewer and returns to the acta form |

## Non-goals

- Changing acta data, numbering, or print layout of `actas.rdlc`
- Changing other dialogs on the same page
- Changing print viewers on other pages that reuse a similar modal
