# Tasks: Ajustar vista previa del acta

**Input**: Design documents from `/specs/002-fit-acta-preview/`

**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/

**Tests**: No automated tests requested. Verification is manual with `specs/002-fit-acta-preview/quickstart.md`.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- Web Forms page: `Vista/Acta_entrega.aspx`
- Code-behind: `Vista/Acta_entrega.aspx.cs`
- Print layout (do not change): `Vista/actas.rdlc`
- Deployment copy (do not use as the only fix): `publish_web/Vista/Acta_entrega.aspx`

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Confirm the current fitted-preview scope and record the live viewer state before changing UI

- [X] T001 Review `specs/002-fit-acta-preview/spec.md`, `plan.md`, `research.md`, `data-model.md`, and `contracts/print-preview.md` and confirm the change is limited to the on-screen preview of Actas de Entrega
- [X] T002 Record the current print viewer in `Vista/Acta_entrega.aspx` (`acta-print-modal`, `acta-print-dialog`, `ReportViewer1` at `Width="100%"` `Height="100%"` with no `ZoomMode`, zoom still at 100%) so the later fit change can be compared and rolled back

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Isolate the print preview from the rest of the page and lock the printed layout before any story work

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [X] T003 Identify the enlarged print viewer styles, container, header, body, and `ReportViewer1` in `Vista/Acta_entrega.aspx` without changing other dialogs (`Nuevotercero`, `panelubicacion`, `panelarea`)
- [X] T004 Confirm `imprimir()` and `btncerrarimprime_Click` in `Vista/Acta_entrega.aspx.cs` remain the open/close path for the viewer, and that access still depends on the existing authenticated page session
- [X] T005 Confirm `Vista/actas.rdlc` stays unchanged (`PageWidth` 21cm, `PageHeight` 29.7cm) so the printed acta layout is preserved
- [X] T006 Confirm `ReportViewer1` in `Vista/Acta_entrega.aspx` still has `ShowZoomControl="True"`, `ShowPrintButton="True"`, and `ShowExportControls="True"` before changing preview scale

**Checkpoint**: Foundation ready - user story implementation can now begin

---

## Phase 3: User Story 1 - Ver el acta completa sin desplazamiento horizontal (Priority: P1) 🎯 MVP

**Goal**: Fit the on-screen acta preview inside the already enlarged viewer so a one-item acta is readable at a letter-like size without horizontal scrolling

**Independent Test**: Open a one-item acta (ideally 3193), click Imprimir, and confirm logo, NIT, `Acta No.`, complete date, recipient data, items, and the three signatures are readable without moving the document sideways; the viewer still occupies most of the screen

### Implementation for User Story 1

- [X] T007 [US1] Keep the current near-fullscreen styles and markup for `.acta-print-modal`, `.acta-print-dialog`, and `.acta-print-viewer` in `Vista/Acta_entrega.aspx` so FR-001 remains true while only the inner preview scale changes
- [X] T008 [US1] Set `ReportViewer1` in `Vista/Acta_entrega.aspx` to open fitted to the viewer (`ZoomMode="FullPage"` first) so a one-item acta targets a letter-like reading size instead of 100% zoom, without editing `publish_web/Vista/Acta_entrega.aspx` as the only source
- [ ] T009 [US1] If `FullPage` makes the acta text too small to read on desktop, switch `ReportViewer1` in `Vista/Acta_entrega.aspx` to `ZoomMode="PageWidth"` so the page still fits the visible width without horizontal scrolling
- [X] T010 [US1] Keep `ReportViewer1` at `Width="100%"` and `Height="100%"` in `Vista/Acta_entrega.aspx`, and change `Vista/Acta_entrega.aspx.cs` only if the zoom mode cannot be declared on the page control
- [X] T011 [US1] Confirm the preview still shows the acta fields from `specs/002-fit-acta-preview/data-model.md` (`Número de acta`, `Fecha`, `Nombre del receptor`, `Ubicación`, `Área`, `Serial`, `Nombre del activo`, `Modelo`, `Observaciones`, `Cantidad de ítems`, `Firmas`) and that "El ajuste de tamaño no recalcula ni altera los datos del acta."
- [ ] T012 [US1] Manually verify User Story 1 with scenario V1 in `specs/002-fit-acta-preview/quickstart.md`, including "Un acta de un ítem en escritorio no debe exigir desplazamiento horizontal." and the complete date such as `2026-12-16`

**Checkpoint**: At this point, User Story 1 should be fully functional and testable independently

---

## Phase 4: User Story 2 - Conservar la lectura cuando el acta es más larga (Priority: P2)

**Goal**: Keep tall actas fully reachable and keep paginate, export, print, and close working on the fitted viewer

**Independent Test**: Open an acta with several items or long text if one exists, scroll to the last item and signatures, then paginate if needed, export or print, and close back to the acta form without losing data

### Implementation for User Story 2

- [X] T013 [US2] Keep vertical overflow on `.acta-print-viewer` and the modal body in `Vista/Acta_entrega.aspx` so "Si el acta es más alta que el visor, el desplazamiento vertical debe llegar a las firmas."
- [X] T014 [US2] Confirm `ReportViewer1` in `Vista/Acta_entrega.aspx` still exposes pagination, export, and print after the preview fit, and that print/export still use the official layout from `Vista/actas.rdlc`
- [X] T015 [P] [US2] Confirm `btncerrarimprime_Click` in `Vista/Acta_entrega.aspx.cs` still hides `Imprime` and that "Cerrar el visor no borra ni altera el acta."
- [X] T016 [US2] Confirm a failed acta load still shows the current notice and that the viewer can still be closed from `Vista/Acta_entrega.aspx`
- [ ] T017 [US2] Manually verify User Story 2 with scenario V2 in `specs/002-fit-acta-preview/quickstart.md`

**Checkpoint**: At this point, User Stories 1 AND 2 should both work independently

---

## Phase 5: User Story 3 - Mantener usable la vista en una ventana menor (Priority: P3)

**Goal**: Keep the fitted acta readable when the browser window is narrower than the document

**Independent Test**: Narrow the browser, open the viewer, and confirm the full acta can still be reached by available space or scrolling

### Implementation for User Story 3

- [X] T018 [US3] Keep or adjust the narrow-window overflow rules for `.acta-print-dialog` and `.acta-print-viewer` in `Vista/Acta_entrega.aspx` so the fitted preview does not hide acta content when the window is narrower
- [X] T019 [US3] Confirm "El acceso sigue dependiendo de la sesión autenticada de la Intranet." still holds for `Vista/Acta_entrega.aspx` after the preview fit
- [ ] T020 [US3] Manually verify User Story 3 with scenario V3 in `specs/002-fit-acta-preview/quickstart.md`

**Checkpoint**: All user stories should now be independently functional

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Non-regression, publish source, and rollback readiness

- [X] T021 Confirm `Vista/actas.rdlc`, `Vista/Baja_Activos.aspx`, `Vista/List_Novedades.aspx`, `Vista/Acta_ent.aspx`, `Vista/act_Mant.aspx`, and `Vista/JobDelivery.aspx` were not changed
- [ ] T022 Confirm other dialogs on `Vista/Acta_entrega.aspx` still open and close as before, per scenario V4 in `specs/002-fit-acta-preview/quickstart.md`
- [ ] T023 Run the full validation in `specs/002-fit-acta-preview/quickstart.md` on the running site after publishing from `Vista/Acta_entrega.aspx`, not only from `publish_web`
- [X] T024 Confirm rollback remains: restore the previous `Vista/Acta_entrega.aspx` and republish or copy that page to IIS, with no database or IIS changes

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3+)**: All depend on Foundational phase completion
  - US1 is the MVP and should land first because US2 and US3 verify the fitted preview
  - US2 can start after US1 preview fit exists
  - US3 can start after US1 preview fit exists
- **Polish (Final Phase)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P2)**: Depends on US1 preview fit; independently testable by using a tall acta and print/export/close
- **User Story 3 (P3)**: Depends on US1 preview fit; independently testable by narrowing the window

### Within Each User Story

- Keep the enlarged viewer before changing preview zoom
- Declare zoom on `Vista/Acta_entrega.aspx` before any code-behind change
- Preview fit before manual verification
- Story complete before moving to next priority

### Parallel Opportunities

- T015 can run in parallel with T014 because it inspects `Vista/Acta_entrega.aspx.cs` while T014 inspects `Vista/Acta_entrega.aspx`
- Most other tasks touch `Vista/Acta_entrega.aspx` and should stay sequential

---

## Parallel Example: User Story 2

```bash
# After US1 preview fit is in place:
Task: "T014 [US2] Confirm ReportViewer1 in Vista/Acta_entrega.aspx still exposes pagination, export, and print"
Task: "T015 [P] [US2] Confirm btncerrarimprime_Click in Vista/Acta_entrega.aspx.cs still hides Imprime"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Test User Story 1 independently with quickstart V1
5. Deploy/demo if a one-item acta is readable without horizontal scrolling

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready
2. Add User Story 1 → Test independently → Deploy/Demo (MVP)
3. Add User Story 2 → Test independently → Deploy/Demo
4. Add User Story 3 → Test independently → Deploy/Demo
5. Finish polish and full quickstart validation

### Parallel Team Strategy

This feature is a single-page UI change. One implementer should own `Vista/Acta_entrega.aspx`. A second person can verify close behavior in `Vista/Acta_entrega.aspx.cs` during US2.

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Do not edit `publish_web` as the only copy of the fix
- Do not change `Vista/actas.rdlc`
- Prefer a page-only change so the server can receive `Vista/Acta_entrega.aspx` even if compile tools are missing
- Commit after each task or logical group only if the user asks
