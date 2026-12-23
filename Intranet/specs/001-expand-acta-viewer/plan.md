# Implementation Plan: Ampliar visualizador de actas de entrega

**Branch**: `001-expand-acta-viewer` | **Date**: 2026-12-23 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/001-expand-acta-viewer/spec.md`

**Note**: This template is filled in by the `/speckit-plan` command; its definition describes the execution workflow.

## Summary

El visor de impresión de Actas de Entrega recorta el acta porque el diálogo usa
`modal-lg` y el `ReportViewer` no tiene alto útil. El enfoque es ampliar solo
ese visor en `Vista/Acta_entrega.aspx` hasta ocupar al menos el 90% de la
pantalla, dejar el acta legible a lo ancho y conservar imprimir, exportar,
paginar y cerrar. No se cambian datos, `actas.rdlc` ni visores de otras
páginas.

## Technical Context

**Language/Version**: C# / ASP.NET Web Forms, .NET Framework 4.8

**Primary Dependencies**: Microsoft ReportViewer WebForms 15.x, AdminLTE,
Bootstrap modal markup already used by the page

**Storage**: N/A for this feature; acta data continues to load as today

**Testing**: Manual verification on the running site; no UI automation suite

**Target Platform**: IIS, Intranet application pool with 32-bit enabled

**Project Type**: Web application (existing Web Forms intranet)

**Performance Goals**: Viewer opens in the same interaction as today; user can
review and close within 1 minute

**Constraints**: Keep login/session behavior; do not change print layout;
page-local UI change only; source of truth is `Vista/Acta_entrega.aspx`, not
`publish_web`

**Scale/Scope**: One page, one print viewer; other Actas dialogs and other
report pages stay unchanged

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | Notes |
|-----------|--------|-------|
| I. Preserve Operational Behavior | PASS | Login, session, acta data, print and close stay the same |
| II. Stay on the Current Stack | PASS | Remains Web Forms 4.8 + ReportViewer on IIS |
| III. Protect Data Access Boundaries | PASS | No new queries or credential handling |
| IV. Session and Credential Safety | PASS | Viewer remains behind the existing authenticated page |
| V. Prefer Local, Reversible Changes | PASS | Only the print viewer markup/styles on `Acta_entrega.aspx` |
| Runtime: ReportViewer handlers | PASS | `Web.config` handlers stay unchanged |
| Runtime: publish from source | PASS | Change the project page, then publish |

Post-design re-check: PASS. Research kept the change local and reversible.

## Project Structure

### Documentation (this feature)

```text
specs/001-expand-acta-viewer/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── print-viewer.md
└── tasks.md             # created later by /speckit-tasks
```

### Source Code (repository root)

```text
Vista/
├── Acta_entrega.aspx      # print modal markup and page-local viewer styles
├── Acta_entrega.aspx.cs   # no data changes expected; close/print stay as today
└── actas.rdlc             # unchanged print layout

publish_web/               # deployment copy only; not the source of the fix
```

**Structure Decision**: Single existing Web Forms page. Implementation touches
`Vista/Acta_entrega.aspx`. Code-behind changes only if the viewer needs an
explicit height after the layout change. Other pages that use `modalprint` are
out of scope.

## Implementation approach

1. Replace the print dialog sizing on `Vista/Acta_entrega.aspx` so the dialog
   uses nearly the full viewport instead of `modal-lg`.
2. Give the viewer body a usable height and vertical overflow.
3. Keep `ReportViewer1` at `Width="100%"` and set a height that fills the
   viewer body.
4. Leave toolbar actions, `imprimir()`, and `btncerrarimprime_Click` intact.
5. Verify with [quickstart.md](./quickstart.md) after publish.

## Rollback

Restore the previous `Vista/Acta_entrega.aspx` and republish. No database or
IIS configuration rollback is required.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No constitution violations.
