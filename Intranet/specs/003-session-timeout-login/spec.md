# Feature Specification: Cerrar sesión vencida hacia el login

**Feature Branch**: `003-session-timeout-login`

**Created**: 2026-12-23

**Status**: Draft

**Input**: User description: "por inactividad la aplicacion se desconecta pero en muchas ocaciones solo lanza una excepcion no controlada y la idea es que cierre las sessiones y que lance el loggin y no esta excepcion"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Volver al login cuando la sesión vence (Priority: P1)

Un usuario autenticado deja la Intranet inactiva. Al volver a usar una
pantalla interna, por ejemplo Actas de Entrega, la sesión ya no está
disponible. Hoy, en muchas ocasiones, en lugar de pedir de nuevo el ingreso
aparece una página de error del servidor con un mensaje técnico de
referencia no establecida. El usuario necesita que la aplicación cierre la
sesión vencida y lo lleve a la pantalla de login.

**Why this priority**: El error bloquea el trabajo y deja al usuario sin un
camino claro para volver a entrar. El caso reportado ocurre al abrir Actas
de Entrega después de la inactividad.

**Independent Test**: Iniciar sesión, esperar a que venza por inactividad,
abrir o recargar una pantalla interna y comprobar que aparece el login y no
la página de error.

**Acceptance Scenarios**:

1. **Given** un usuario que había iniciado sesión y cuya sesión ya venció
   por inactividad, **When** abre o recarga Actas de Entrega, **Then** ve la
   pantalla de login y no una página de error del servidor.
2. **Given** la sesión vencida, **When** el usuario intenta continuar en
   otra pantalla interna de la Intranet, **Then** también es enviado al
   login, sin mensaje técnico de fallo no controlado.
3. **Given** la sesión vencida, **When** el usuario pulsa una acción de la
   pantalla, como guardar, imprimir o consultar, **Then** la aplicación no
   continúa esa acción y lo lleva al login.

---

### User Story 2 - Dejar la sesión realmente cerrada (Priority: P2)

Cuando la inactividad termina la sesión, no basta con mostrar el login. La
sesión anterior debe quedar cerrada, de modo que el usuario no pueda seguir
viendo datos internos con solo usar el botón Atrás o recargar la pantalla
anterior.

**Why this priority**: Si la sesión queda a medias, alguien podría ver
información de la empresa después del vencimiento.

**Independent Test**: Provocar el vencimiento, llegar al login y luego usar
Atrás o reabrir la dirección de una pantalla interna; debe pedirse de nuevo
el ingreso.

**Acceptance Scenarios**:

1. **Given** que la aplicación ya envió al usuario al login por sesión
   vencida, **When** usa Atrás o reabre una pantalla interna, **Then** no ve
   datos de trabajo y vuelve a pedirse el login.
2. **Given** una sesión vencida, **When** el usuario llega al login,
   **Then** debe autenticarse de nuevo para entrar a cualquier pantalla
   interna.

---

### User Story 3 - Seguir trabajando con normalidad si la sesión sigue activa (Priority: P3)

Mientras la sesión siga vigente, el usuario debe poder entrar, navegar y
usar las pantallas como hoy. El aviso de sesión terminada y el login solo
aparecen cuando la sesión ya no es válida.

**Why this priority**: El arreglo no debe interrumpir el uso diario ni
cambiar el ingreso correcto.

**Independent Test**: Iniciar sesión y usar Actas de Entrega u otra
pantalla interna sin esperar el vencimiento; el trabajo continúa y no se
pide login de nuevo.

**Acceptance Scenarios**:

1. **Given** un usuario con sesión vigente, **When** abre Actas de Entrega
   u otra pantalla interna, **Then** la pantalla carga con sus datos y no
   lo envía al login.
2. **Given** un usuario que acaba de volver a autenticarse después del
   vencimiento, **When** entra otra vez a la Intranet, **Then** puede
   trabajar con el mismo flujo de login actual.

---

### Edge Cases

- Si el usuario recarga una pantalla interna después del vencimiento, debe
  ver el login y no la página de error.
- Si pulsa un botón después del vencimiento, la acción no debe ejecutarse
  con una sesión incompleta.
- Si abre directamente la dirección de una pantalla interna sin sesión
  válida, debe llegar al login.
- Si solo falta una parte de los datos de sesión, por ejemplo el usuario o
  la empresa, el acceso interno debe tratarse como sesión no válida.
- La pantalla de login debe seguir abriendo aunque no haya sesión.
- Un aviso de sesión terminada puede mostrarse, pero nunca debe sustituirse
  por la página de error técnico.
- Varias pestañas abiertas con la misma sesión vencida deben terminar en el
  login al usarse de nuevo.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Cuando la sesión venza por inactividad, la aplicación MUST
  cerrar esa sesión.
- **FR-002**: Cuando la sesión ya no sea válida, la aplicación MUST llevar
  al usuario a la pantalla de login.
- **FR-003**: Cuando la sesión ya no sea válida, la aplicación MUST NOT
  mostrar una página de error del servidor ni un mensaje técnico de fallo
  no controlado.
- **FR-004**: El comportamiento de cierre y envío al login MUST aplicar al
  abrir, recargar o accionar pantallas internas, incluido Actas de Entrega.
- **FR-005**: Después del vencimiento, el usuario MUST autenticarse de
  nuevo antes de ver datos internos.
- **FR-006**: Mientras la sesión siga vigente, las pantallas internas MUST
  seguir funcionando como hoy.
- **FR-007**: El login MUST seguir autenticando con el flujo actual de
  usuario, clave y empresa.
- **FR-008**: La pantalla de login MUST permanecer accesible sin una sesión
  previa.

### Key Entities

- **Sesión de trabajo**: Estado temporal del usuario autenticado, con
  identidad, perfil y empresa. Vence por inactividad.
- **Pantalla de login**: Punto de ingreso donde el usuario vuelve a
  autenticarse cuando la sesión ya no es válida.
- **Pantalla interna**: Cualquier pantalla de trabajo de la Intranet que
  requiere una sesión vigente, como Actas de Entrega.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: En el 100% de las pruebas de sesión vencida, el usuario llega
  al login y no ve la página de error del servidor.
- **SC-002**: En el 100% de esas pruebas, reabrir o retroceder a una
  pantalla interna vuelve a pedir el login.
- **SC-003**: Un usuario con sesión vigente abre Actas de Entrega y
  continúa el trabajo sin ser enviado al login.
- **SC-004**: Después del vencimiento, el usuario puede volver a
  autenticarse y entrar a la Intranet en menos de 1 minuto.
- **SC-005**: El 100% de las acciones intentadas con sesión vencida no
  modifican datos y terminan en el login.

## Assumptions

- El tiempo actual de inactividad se conserva; este pedido cambia la
  respuesta al vencimiento, no la duración de la sesión.
- El alcance es toda la Intranet autenticada, no solo Actas de Entrega. Esa
  pantalla es el ejemplo reportado.
- El login actual se reutiliza; no se pide un nuevo método de ingreso.
- Puede mantenerse el aviso actual de sesión terminada, siempre que después
  se muestre el login.
- Los errores ajenos al vencimiento de sesión, como una falla real de
  datos, quedan fuera de este cambio.
- No se incluyen en esta especificación claves, cadenas de conexión ni
  otros secretos que aparezcan en el error técnico reportado.
