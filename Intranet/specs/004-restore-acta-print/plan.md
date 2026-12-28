# Implementation Plan: Restaurar impresión del acta

**Branch**: `004-restore-acta-print` | **Date**: 2026-12-28 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/004-restore-acta-print/spec.md`

**Note**: This template is filled in by the `/speckit-plan` command; its definition describes the execution workflow.

## Summary

Al pulsar Imprimir en Actas de Entrega, la ventana abre pero ReportViewer
muestra "Browser no es compatible" y no dibuja el acta. La página anfitriona
`Vista/Main.Master` no declara modo de estándares en su `<head>` real, y
`Vista/Acta_entrega.aspx` emite un `<head>` anidado fuera de ese encabezado.
El enfoque es declarar `IE=edge` en el master, quitar el `<head>` inválido
de la página de actas, y conservar el visor amplio, `ZoomMode="FullPage"` y
el diseño de `actas.rdlc`. El cambio es de marcado y se puede copiar a IIS
sin recompilar.

## Technical Context

**Language/Version**: C# / ASP.NET Web Forms, .NET Framework 4.8

**Primary Dependencies**: Microsoft ReportViewer WebForms 15.x; master
`Vista/Main.Master`; página `Vista/Acta_entrega.aspx`

**Storage**: N/A for this feature; acta data continues to load as today

**Testing**: Manual verification on the running site; no UI automation suite

**Target Platform**: IIS, Intranet application pool with 32-bit enabled

**Project Type**: Web application (existing Web Forms intranet)

**Performance Goals**: Print preview appears in the same interaction as
today; a one-item acta can be reviewed in under 10 seconds after Imprimir

**Constraints**: Keep enlarged viewer and fitted preview; do not change
print layout, login, or session timeout; page/master markup only; source of
truth is the project, not `publish_web`. Server compile is still blocked, so
prefer files that can be copied (`.Master`, `.aspx`).

**Scale/Scope**: Actas de Entrega print viewer; other report pages stay
unchanged unless the same message is confirmed later

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | Notes |
|-----------|--------|-------|
| I. Preserve Operational Behavior | PASS | Login, session, acta query, print and close stay the same |
| II. Stay on the Current Stack | PASS | Remains Web Forms 4.8 + ReportViewer on IIS |
| III. Protect Data Access Boundaries | PASS | No new queries or credential handling |
| IV. Session and Credential Safety | PASS | Acta_entrega remains behind the existing session gate |
| V. Prefer Local, Reversible Changes | PASS | Only standards meta on `Main.Master` and nested head cleanup on `Acta_entrega.aspx` |
| Runtime: ReportViewer handlers | PASS | `Web.config` handlers stay unchanged |
| Runtime: publish from source | PASS | Change project markup, then copy `.Master` and `.aspx` to IIS |

Post-design re-check: PASS. Research kept the change local, left report data
and printed layout unchanged, and preserved the enlarged fitted viewer.

## Project Structure

### Documentation (this feature)

```text
specs/004-restore-acta-print/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── print-preview.md
└── tasks.md             # created later by /speckit-tasks
```

### Source Code (repository root)

```text
Vista/
├── Main.Master              # add standards meta in the real <head>
├── Acta_entrega.aspx        # remove nested <head>; keep viewer layout
├── Acta_entrega.aspx.cs     # unchanged
└── actas.rdlc               # unchanged
```

**Structure Decision**: Existing Web Forms intranet. This feature touches
only host-page markup for the acta print viewer. No new projects, packages,
or data methods.

## Implementation notes

1. In `Vista/Main.Master`, insert
   `<meta http-equiv="X-UA-Compatible" content="IE=edge">` as the first
   element inside the real `<head>`, before charset and CSS.
2. In `Vista/Acta_entrega.aspx`, remove the nested `<head>...</head>` from
   the `head` content placeholder. Leave the viewer CSS, modal size, and
   `ZoomMode="FullPage"` as they are.
3. Do not move `ContentPlaceHolder ID="head"` in this feature.
4. Do not change `Acta_entrega.aspx.cs`, `actas.rdlc`, `Web.config`, or
   `Global.asax`.
5. Publish by copying `Vista/Main.Master` and `Vista/Acta_entrega.aspx` to
   `C:\inetpub\wwwroot\publish_web\Vista\`, then recycle `intranet_`.
6. Rollback: restore the previous copies of those two files on IIS and
   recycle the pool.

## Complexity Tracking

No constitution violations. The master meta is required because the acta
page inherits that host `<head>`; it is the smallest change that ReportViewer
can actually see.
