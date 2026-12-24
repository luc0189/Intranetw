# UI Contract: Sesión vencida hacia el login

## Public entry

- Actor: cualquier visitante.
- Trigger: abrir `Login.aspx` sin sesión válida.
- Result: la pantalla de login se muestra y permite autenticarse con el
  flujo actual.

## Expired or missing session

- Actor: usuario que tenía sesión o visitante que abre una pantalla
  interna.
- Trigger: abrir, recargar o accionar una pantalla interna cuando falta el
  usuario o la empresa.
- Result:
  - La sesión queda cerrada.
  - El usuario llega a `Login.aspx`.
  - No aparece la página de error del servidor.
  - La acción pedida, como guardar o imprimir, no se ejecuta.

## Active session

- Actor: usuario autenticado con usuario y empresa en sesión.
- Trigger: abrir o usar una pantalla interna, incluido Actas de Entrega.
- Result: la pantalla funciona como hoy y no se pide login de nuevo.

## After redirect

| Action | Expected result |
|--------|-----------------|
| Usar Atrás después del login | No se ven datos internos; se pide login |
| Reabrir la dirección de una pantalla interna | Se pide login |
| Autenticarse de nuevo | El usuario entra con el flujo actual |
| Abrir login otra vez | El login sigue disponible |

## Non-goals

- Cambiar la duración actual de inactividad
- Cambiar el método de autenticación
- Ocultar errores ajenos al vencimiento de sesión
- Rediseñar pantallas internas
