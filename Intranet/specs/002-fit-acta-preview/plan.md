# Implementation Plan: Ajustar vista previa del acta

**Branch**: `002-fit-acta-preview` | **Date**: 2026-12-23 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/002-fit-acta-preview/spec.md`

**Note**: This template is filled in by the `/speckit-plan` command; its definition describes the execution workflow.

## Summary

El visor de Actas de Entrega ya es amplio, pero la vista previa abre al 100% y
el acta A4 no cabe dentro del área útil: aparecen barras horizontal y vertical.
El enfoque es conservar la ventana grande y ajustar solo la escala interna del
reporte en `Vista/Acta_entrega.aspx`, para que un acta de un ítem se lea a un
tamaño cercano a carta sin desplazamiento horizontal. No se cambian datos ni
el formato impreso de `actas.rdlc`.

## Technical Context

**Language/Version**: C# / ASP.NET Web Forms, .NET Framework 4.8

**Primary Dependencies**: Microsoft ReportViewer WebForms 15.x, visor ampliado
ya publicado en `Vista/Acta_entrega.aspx`

**Storage**: N/A for this feature; acta data continues to load as today

**Testing**: Manual verification on the running site; no UI automation suite

**Target Platform**: IIS, Intranet application pool with 32-bit enabled

**Project Type**: Web application (existing Web Forms intranet)

**Performance Goals**: Viewer opens in the same interaction as today; a
one-item acta can be reviewed in under 30 seconds

**Constraints**: Keep the enlarged viewer; fit the preview inside it; do not
change print layout; page-local change; source of truth is
`Vista/Acta_entrega.aspx`. Server compile is currently blocked until Build
Tools are available, so prefer a page-only change that can be copied as
`.aspx`.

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
| V. Prefer Local, Reversible Changes | PASS | Only the print preview scale on `Acta_entrega.aspx` |
| Runtime: ReportViewer handlers | PASS | `Web.config` handlers stay unchanged |
| Runtime: publish from source | PASS | Change the project page, then publish or copy the `.aspx` |

Post-design re-check: PASS. Research kept the change local, left the printed
layout unchanged, and preserved vertical scrolling for tall actas.

## Project Structure

### Documentation (this feature)

```text
specs/002-fit-acta-preview/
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
├── Acta_entrega.aspx      # preview zoom/fit inside the existing large viewer
├── Acta_entrega.aspx.cs   # only if the zoom mode cannot be declared on the page
└── actas.rdlc             # unchanged printed layout

publish_web/               # deployment copy only; not the source of the fix
```

**Structure Decision**: Single existing Web Forms page. Implementation touches
`Vista/Acta_entrega.aspx`. Code-behind changes only if the preview fit needs
an explicit zoom after the report loads. Other report pages stay out of scope.

## Implementation approach

1. Keep the current near-fullscreen viewer styles and markup.
2. Change the internal preview so the report opens fitted to the viewer,
   targeting a letter-like reading size instead of 100% zoom.
3. Prefer a page declaration on `ReportViewer1` so the server can receive the
   `.aspx` even while compile tools are missing.
4. Keep vertical overflow for actas that remain taller than the viewer.
5. Leave toolbar actions, `imprimir()`, and `btncerrarimprime_Click` intact.
6. Verify with [quickstart.md](./quickstart.md) on the published site.

## Rollback

Restore the previous `Vista/Acta_entrega.aspx` and republish or copy that
page to IIS. No database or IIS configuration rollback is required.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No constitution violations.
