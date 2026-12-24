# Research: Cerrar sesión vencida hacia el login

## 1. Por qué aparece la excepción al vencer la sesión

**Decision**: Tratar el fallo como una sesión incompleta que las pantallas
internas usan antes de validarla, no como un error de datos de Actas de
Entrega.

**Rationale**: La sesión de la Intranet vence a los 20 minutos de
inactividad. `Main.Master` sí intenta enviar al login cuando faltan el
usuario o la empresa, pero solo en la primera carga y después de que la
página interna ya empezó a ejecutarse. En Actas de Entrega, `Page_Load`
llama a `llenapersonas()` y lee `Session["BD"]` sin comprobar si sigue
existiendo. El resultado es la página de error con referencia no
establecida. `customErrors` está apagado, así que el usuario ve el detalle
técnico.

**Alternatives considered**:
- Corregir solo `Acta_entrega.aspx.cs`: rechazado; la spec cubre toda la
  Intranet y hay pantallas sin esa comprobación, incluidas varias de
  Sistema que no usan `Main.Master`.
- Encender `customErrors` para ocultar el detalle: rechazado; ocultaría
  también fallos reales y no cerraría la sesión ni abriría el login.

## 2. Dónde validar la sesión

**Decision**: Agregar un control único de aplicación en `Global.asax` /
`Global.asax.cs` que, antes de ejecutar cualquier pantalla interna, exija
usuario y empresa en sesión. Si faltan, cierra la sesión y redirige a
`Login.aspx`.

**Rationale**: El evento de adquisición de sesión ocurre antes del
`Page_Load` de la pantalla. Así Actas de Entrega y el resto de páginas no
llegan a leer una sesión vacía. Es el cambio más pequeño que cubre páginas
con distintos masters y páginas sin master.

**Alternatives considered**:
- Repetir la comprobación en cada página: rechazado; hay decenas de
  pantallas y el riesgo de olvidar alguna es alto.
- Confiar solo en `Main.Master`: rechazado; el master carga tarde, no
  revisa postbacks y no cubre `Sistema.Master`, `Menu.Master`,
  `Principal.Master`, `Inventario.Master`, `COVID.Master` ni páginas como
  `Vista/Sistema/Consultor.aspx`.
- Un módulo HTTP nuevo: rechazado; `Global.asax` basta y no agrega
  dependencias.

## 3. Qué cuenta como sesión válida

**Decision**: Una sesión interna es válida solo si existen y no están
vacíos el usuario y la empresa. Si falta cualquiera de los dos, se trata
como sesión vencida.

**Rationale**: `Main.Master` ya usa esa pareja. `Login.aspx` en su primera
carga puede dejar el usuario vacío; por eso no basta con preguntar si el
valor es nulo.

**Alternatives considered**:
- Validar solo el usuario: rechazado; el error reportado ocurre al leer la
  empresa.
- Validar también perfil y centro de costo en esta feature: diferido; no
  es necesario para detener la excepción y el envío al login.

## 4. Cierre real de la sesión

**Decision**: Al detectar sesión inválida, limpiar los valores de sesión,
abandonarla y redirigir a `Login.aspx`. El login queda fuera de ese
bloqueo para poder autenticarse de nuevo.

**Rationale**: FR-001 y FR-005. Hoy `salir()` solo borra algunas claves y
no abandona la sesión. El vencimiento debe dejar el estado inservible para
Atrás o una recarga.

**Alternatives considered**:
- Solo redirigir sin abandonar: rechazado; una sesión a medias podría
  seguir viva.
- Cambiar el tiempo de 20 minutos: fuera de alcance; la spec conserva la
  duración actual.

## 5. Login, recursos públicos y errores ajenos

**Decision**: Dejar pasar `Login.aspx`, archivos estáticos y el controlador
de ReportViewer. No convertir cualquier error de la aplicación en un
envío al login. Los fallos que no sean de sesión vencida siguen su
comportamiento actual.

**Rationale**: FR-007, FR-008 y la asunción de que los errores ajenos al
vencimiento quedan fuera de este cambio.

**Alternatives considered**:
- Capturar toda excepción no controlada y mandar al login: rechazado;
  escondería fallos reales de datos o de reportes.

## 6. Defensa adicional en el master principal

**Decision**: Mantener el aviso actual de sesión terminada en
`Vista/Main.Master.cs`, y hacer que esa comprobación también aplique en
postbacks. El control de `Global.asax` sigue siendo la barrera principal.

**Rationale**: El master ya redirige al login en la primera carga. Cubrir
también las acciones posteriores evita que un postback se escape si el
control global no llegara a ejecutarse. No hace falta reescribir cada
master si `Global.asax` ya corta la petición.

**Alternatives considered**:
- Quitar la comprobación del master: rechazado; el aviso actual puede
  conservarse y no estorba.

## 7. Despliegue y verificación

**Decision**: Compilar en el equipo de desarrollo y publicar
`Global.asax` junto con `bin/Intranet.dll`. No cambiar
`sessionState timeout="20"` ni las cadenas de conexión. Verificar login,
Actas de Entrega con sesión vigente, y el mismo flujo después del
vencimiento.

**Rationale**: Es una aplicación Web Forms compilada. El servidor IIS no
tiene ahora un compilador usable, así que el DLL debe salir del equipo
local. Copiar solo un `.aspx` no alcanza.

**Alternatives considered**:
- Publicar solo `Global.asax` sin recompilar: rechazado; el código
  subyacente vive en `Intranet.dll`.
