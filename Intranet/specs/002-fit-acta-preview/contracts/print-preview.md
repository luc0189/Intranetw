# UI Contract: Vista previa ajustada del acta de entrega

## Entry

- Actor: usuario autenticado en Actas de Entrega.
- Trigger: acción `Imprimir` sobre un acta abierta.
- Result: se muestra el visualizador amplio con el acta ajustada dentro.

## Layout contract

On a typical desktop viewport, for a one-item acta:

- The viewer remains near full screen.
- The preview fits the visible width; there is no horizontal scrollbar.
- Header, full date, recipient data, items, and the three signature lines are
  readable without moving the document sideways.
- If the fitted page also fits the available height, the signatures are
  visible without vertical scrolling.

When the acta is taller than the viewer:

- Vertical scrolling reaches the last item and the signatures.

On a narrower window:

- The user can still reach 100% of the acta content by scrolling if needed.

## Actions contract

| Action | Expected result |
|--------|-----------------|
| Paginate | Shows the selected acta page inside the fitted viewer |
| Export | Produces the acta in the current export formats |
| Print | Starts the current print flow with the official acta layout |
| Close | Hides the viewer and returns to the acta form |

## Non-goals

- Changing acta data, numbering, or the printed page size of `actas.rdlc`
- Changing other dialogs on the same page
- Changing print viewers on other pages
