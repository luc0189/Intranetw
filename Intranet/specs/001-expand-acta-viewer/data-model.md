# Data Model: Ampliar visualizador de actas de entrega

Esta feature no crea ni modifica tablas, consultas ni persistencia. El
visualizador sigue mostrando el acta ya cargada.

## Acta de entrega (solo lectura en esta feature)

Documento que el visor presenta. Los campos visibles que deben caber en
pantalla son:

| Campo | Uso en la vista |
|-------|-----------------|
| Número de acta | Encabezado `Acta No.` |
| Fecha | Encabezado; hoy aparece recortada |
| Nombre del receptor | Fila de identificación |
| Ubicación | Fila de identificación |
| Área | Fila de identificación |
| Serial | Tabla de ítems |
| Nombre del activo | Tabla de ítems |
| Modelo | Tabla de ítems |
| Observaciones | Debajo de cada ítem |
| Cantidad de ítems | Pie del listado |
| Firmas | Entrega, recibe y líder de sala |

## Visualizador de impresión

Estado de presentación, no entidad persistida:

| Estado | Significado |
|--------|-------------|
| Oculto | El usuario trabaja en el formulario del acta |
| Visible | El usuario revisa, exporta o imprime el acta |
| Cerrado | Vuelve al formulario; los datos del acta no cambian |

## Validation rules

- El contenido del acta no se recalcula por el cambio de tamaño del visor.
- Cerrar el visor no borra ni altera el acta.
- El acceso sigue dependiendo de la sesión autenticada de la Intranet.
