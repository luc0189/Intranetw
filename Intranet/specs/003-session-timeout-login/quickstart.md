# Quickstart: Cerrar sesión vencida hacia el login

## Prerequisites

- Intranet publicada en IIS, con el login actual funcionando.
- Usuario con acceso a Actas de Entrega.
- Posibilidad de esperar el vencimiento por inactividad o de invalidar la
  sesión de prueba sin cambiar el tiempo oficial de la aplicación.

## Setup

1. Publicar `Global.asax` y `bin/Intranet.dll` compilados desde el
   proyecto, no solo una página `.aspx`.
2. Iniciar sesión en la Intranet.
3. Abrir `Vista/Acta_entrega.aspx`.

No hay migración de base de datos. No cambiar el tiempo de sesión de la
aplicación publicada para esta prueba, salvo en un entorno temporal que
luego se restaure.

## Validation scenarios

### V1. Sesión vigente

1. Iniciar sesión.
2. Abrir Actas de Entrega.
3. Confirmar que la pantalla carga y no envía al login.

Expected: se cumple el contrato de sesión activa en
[session-timeout.md](./contracts/session-timeout.md) y SC-003 de
[spec.md](./spec.md).

### V2. Sesión vencida al abrir una pantalla interna

1. Iniciar sesión y abrir Actas de Entrega.
2. Dejar vencer la sesión por inactividad, o invalidarla en la prueba.
3. Recargar Actas de Entrega o abrirla de nuevo.
4. Confirmar que aparece el login y no la página de error del servidor.

Expected: SC-001. Ver también
[data-model.md](./data-model.md) para la regla de usuario y empresa.

### V3. Acción con sesión vencida

1. Con una pantalla interna abierta, dejar vencer la sesión.
2. Pulsar una acción como imprimir, guardar o consultar.
3. Confirmar que la acción no se completa y que aparece el login.

Expected: SC-005.

### V4. Sesión realmente cerrada

1. Llegar al login después del vencimiento.
2. Usar Atrás o reabrir la dirección de Actas de Entrega.
3. Confirmar que no se ven datos internos y que se pide login.
4. Autenticarse de nuevo y entrar.

Expected: SC-002 y SC-004.

### V5. Otra pantalla interna

1. Repetir V2 en otra pantalla, de preferencia una que no use el master
   principal, por ejemplo un consultor de Sistema.
2. Confirmar el mismo envío al login.

Expected: el alcance no queda limitado a Actas de Entrega.

## Rollback

Si el sitio publicado falla, retirar `Global.asax` del sitio IIS y
restaurar el `bin/Intranet.dll` anterior. No hay cambio de base de datos
que revertir. El tiempo de sesión no debe haber cambiado.
