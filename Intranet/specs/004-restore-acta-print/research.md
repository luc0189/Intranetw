# Research: Restaurar impresión del acta

## 1. Causa del aviso "Browser no es compatible"

**Decision**: Tratar el fallo como un problema de modo de documento de la
página anfitriona, no de datos del acta ni del formato `actas.rdlc`.

**Rationale**: La captura muestra la ventana Imprimir de
`Vista/Acta_entrega.aspx` con el mensaje de ReportViewer que exige un
navegador compatible con estándares. El usuario está en un navegador moderno.
`Vista/Main.Master` declara `<!DOCTYPE html>`, pero su `<head>` no incluye
`X-UA-Compatible` con `IE=edge`. ReportViewer usa esa señal, y
`document.documentMode`, para decidir si puede dibujar el visor. Sin modo de
estándares, sustituye el acta por el aviso.

**Alternatives considered**:
- Pedir al usuario que cambie de navegador: rechazado; la captura ya es un
  navegador de escritorio actual y el aviso sigue saliendo.
- Reinstalar ReportViewer o tocar handlers de `Web.config`: rechazado; el
  visor carga lo bastante como para mostrar su propio mensaje, y un cambio
  de handlers puede tumbar el sitio.
- Cambiar el RDLC o los datos del acta: rechazado; el documento ni siquiera
  llega a mostrarse.

## 2. Dónde corregir el modo de estándares

**Decision**: Agregar la meta de estándares como primera etiqueta dentro del
`<head>` real de `Vista/Main.Master`. En `Vista/Acta_entrega.aspx`, quitar el
`<head>` anidado del content placeholder. No mover ese placeholder en esta
entrega.

**Rationale**: El visor vive en una página que usa `Main.Master`. La meta
tiene que estar en el `<head>` que el navegador realmente lee. El placeholder
`head` del master está después de `</head>`, así que el contenido de
`Acta_entrega.aspx` no entra al encabezado real. Además esa página abre un
segundo `<head>`, lo que deja marcado inválido. Mover el placeholder
afectaría decenas de pantallas que ya inyectan contenido ahí; queda fuera
del alcance mínimo.

**Alternatives considered**:
- Poner la meta solo en `Acta_entrega.aspx`: rechazado; ese content no cae
  dentro del `<head>` real del master.
- Mover `ContentPlaceHolder ID="head"` dentro de `<head>`: útil a futuro,
  pero cambia el marcado de muchas páginas. Se deja para otra entrega si
  hace falta.
- Agregar la meta en todas las masters: fuera de alcance; la spec cubre
  Actas de Entrega.

## 3. Conservar visor amplio y ajuste a pantalla

**Decision**: No tocar el CSS del modal ampliado ni `ZoomMode="FullPage"`.
Tampoco cambiar `actas.rdlc`.

**Rationale**: FR-005 y la historia P2 piden que, al volver a verse el acta,
se mantengan la ventana grande y el ajuste de la vista previa. Esos cambios
ya están en `Acta_entrega.aspx`.

**Alternatives considered**:
- Rehacer el visor: rechazado; el problema actual es el aviso, no el tamaño.
- Volver el zoom a 100%: rechazado; reabriría el scroll horizontal ya
  tratado.

## 4. Publicación sin recompilar

**Decision**: Limitar el cambio a marcado de `Main.Master` y
`Acta_entrega.aspx`. Publicar copiando esos dos archivos al sitio IIS.

**Rationale**: El servidor aún no compila este proyecto con un MSBuild
válido. Un cambio solo de página se puede copiar, igual que el visor
ampliado. No hace falta una DLL nueva si no se toca code-behind.

**Alternatives considered**:
- Esperar a Visual Studio en el servidor: innecesario para un cambio de
  marcado.
- Editar solo `publish_web`: rechazado por la constitución; la fuente es el
  proyecto.

## 5. Verificación

**Decision**: Verificar a mano en el sitio publicado: login, Actas de
Entrega, Imprimir, ver el acta, imprimir/exportar, cerrar. Confirmar también
que una sesión vencida sigue yendo al login.

**Rationale**: No hay suite automatizada. La constitución pide login más la
pantalla cambiada.

**Alternatives considered**:
- Dar por cerrado el cambio solo con revisar el marcado: rechazado; el
  aviso solo se confirma en el visor en ejecución.
