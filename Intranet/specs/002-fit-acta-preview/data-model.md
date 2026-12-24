# Data Model: Ajustar vista previa del acta

Esta feature no crea ni modifica tablas, consultas ni persistencia. El
visualizador sigue mostrando el acta ya cargada.

## Acta de entrega (solo lectura en esta feature)

Documento que la vista previa presenta. Los campos que deben caber en
pantalla para un acta de un ítem son:

| Campo | Uso en la vista |
|-------|-----------------|
| Número de acta | Encabezado `Acta No.` |
| Fecha | Encabezado; debe verse completa |
| Nombre del receptor | Fila de identificación |
| Ubicación | Fila de identificación |
| Área | Fila de identificación |
| Serial | Tabla de ítems |
| Nombre del activo | Tabla de ítems |
| Modelo | Tabla de ítems |
| Observaciones | Debajo de cada ítem |
| Cantidad de ítems | Pie del listado |
| Firmas | Entrega, recibe y líder de sala |

## Vista previa de impresión

Estado de presentación, no entidad persistida:

| Estado | Significado |
|--------|-------------|
| Oculto | El usuario trabaja en el formulario del acta |
| Visible ajustada | El acta se muestra a tamaño de lectura dentro del visor |
| Visible con desplazamiento vertical | El acta es más alta que el visor y se puede bajar |
| Cerrado | Vuelve al formulario; los datos del acta no cambian |

## Validation rules

- El ajuste de tamaño no recalcula ni altera los datos del acta.
- Un acta de un ítem en escritorio no debe exigir desplazamiento horizontal.
- Si el acta es más alta que el visor, el desplazamiento vertical debe llegar
  a las firmas.
- Cerrar el visor no borra ni altera el acta.
- El acceso sigue dependiendo de la sesión autenticada de la Intranet.
