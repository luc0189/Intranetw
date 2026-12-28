# Data Model: Restaurar impresión del acta

This feature does not add or change stored data. The print viewer continues
to use the existing acta record already loaded by Actas de Entrega.

## Entities

### Acta de entrega

Existing operational record shown in the print preview.

- Identifier: número de acta already used on the page
- Display fields already printed today: logo, NIT, fecha, nombre,
  ubicación, área, ítems, firmas
- Relationships: one acta has one or more ítems

No new fields, states, or persistence rules.

### Vista previa de impresión

Transient UI state of the Imprimir dialog.

- Visible: the acta document is drawn in the viewer
- Blocked: the viewer shows "Browser no es compatible" and hides the acta
- Closed: the dialog is dismissed and the user returns to the acta form

Valid transition for this feature: Blocked → Visible, without changing the
acta record.

## Validation rules

- A signed-in user with a valid session can open the preview.
- An expired session must not show acta data; the user is sent to login.
- The printed layout remains the current official acta.

## Out of scope

- Acta numbering, item capture, and database queries
- Report definition `actas.rdlc`
- Other report pages
