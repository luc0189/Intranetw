# Data Model: Cerrar sesión vencida hacia el login

Esta feature no crea tablas ni consultas. Trabaja sobre el estado temporal
de la sesión de trabajo.

## Sesión de trabajo

Estado temporal del usuario autenticado.

| Campo | Uso |
|-------|-----|
| Usuario | Identidad autenticada; obligatorio para pantallas internas |
| Empresa | Base de la compañía elegida al ingresar; obligatorio para pantallas internas |
| Perfil | Se conserva mientras la sesión es válida; no cambia en esta feature |
| Centro de costo | Se conserva mientras la sesión es válida; no cambia en esta feature |

### Validation rules

- Una sesión interna es válida solo si usuario y empresa existen y no
  están vacíos.
- Si falta el usuario o la empresa, la sesión se trata como no válida.
- El login puede abrirse sin una sesión válida.
- Una sesión no válida no puede usarse para leer ni modificar datos
  internos.

## Estados

| Estado | Significado |
|--------|-------------|
| Sin sesión | El usuario está en login o aún no se autenticó |
| Activa | Usuario y empresa presentes; las pantallas internas funcionan |
| Vencida | La inactividad u otra pérdida dejó la sesión incompleta |
| Cerrada | Los valores se limpiaron y la sesión se abandonó |
| Reautenticada | El usuario volvió a ingresar con el login actual |

## Transiciones

```text
Sin sesión -> Activa          : login correcto
Activa -> Vencida             : inactividad o pérdida de usuario/empresa
Vencida -> Cerrada            : la aplicación limpia y abandona la sesión
Cerrada -> Sin sesión         : redirección a Login.aspx
Sin sesión -> Reautenticada   : nuevo login correcto
Reautenticada -> Activa       : el usuario vuelve a las pantallas internas
```

## Pantalla de login

Punto de ingreso. Debe seguir autenticando con usuario, clave y empresa.
No forma parte de los datos persistidos de esta feature.

## Pantalla interna

Cualquier pantalla de trabajo que requiere sesión activa, con o sin
master. Ejemplo reportado: Actas de Entrega.
