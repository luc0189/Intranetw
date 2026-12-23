# Tasks: Ampliar visualizador de actas de entrega

**Input**: Design documents from `/specs/001-expand-acta-viewer/`

**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/

**Tests**: No automated tests requested. Verification is manual with `specs/001-expand-acta-viewer/quickstart.md`.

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

**Purpose**: Confirm the current print viewer and the feature documents before changing UI

- [x] T001 Review `specs/001-expand-acta-viewer/spec.md`, `plan.md`, `research.md`, and `contracts/print-viewer.md` and confirm the change is limited to the print viewer of Actas de Entrega
- [x] T002 Record the current print modal markup in `Vista/Acta_entrega.aspx` (`Imprime`, `modal-lg`, `ReportViewer1`) so the later layout change can be compared and rolled back

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Isolate the print viewer from the rest of the page before any story work

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [x] T003 Identify the print viewer container, header, body, and `ReportViewer1` in `Vista/Acta_entrega.aspx` without changing other dialogs (`Nuevotercero`, `panelubicacion`, `panelarea`)
- [x] T004 Confirm `imprimir()` and `btncerrarimprime_Click` in `Vista/Acta_entrega.aspx.cs` remain the open/close path for the viewer
- [x] T005 Confirm `Vista/actas.rdlc` stays unchanged so the printed acta layout is preserved

**Checkpoint**: Foundation ready - user story implementation can now begin

---

## Phase 3: User Story 1 - Ver el acta completa en pantalla (Priority: P1) 🎯 MVP

**Goal**: Show the delivery acta in a viewer that uses most of the screen and does not clip the document horizontally

**Independent Test**: Open an existing acta, click Imprimir, and confirm header, recipient data, items, and signatures are readable without horizontal clipping; the viewer occupies at least 90% of visible width and height

### Implementation for User Story 1

- [x] T006 [US1] Add page-local near-fullscreen styles for the print viewer in `Vista/Acta_entrega.aspx`, scoped so other dialogs on the same page are unaffected
- [x] T007 [US1] Replace the `modal-lg` sizing of the print dialog in `Vista/Acta_entrega.aspx` so the viewer uses at least 90% of visible width and height, keeping the title `Imprimir` and the close control visible
- [x] T008 [US1] Give the print viewer body in `Vista/Acta_entrega.aspx` a usable height and vertical overflow so a tall acta can be scrolled to the signatures
- [x] T009 [US1] Keep `ReportViewer1` at `Width="100%"` and set a height that fills the viewer body in `Vista/Acta_entrega.aspx`
- [ ] T010 [US1] Manually verify User Story 1 with scenario V1 in `specs/001-expand-acta-viewer/quickstart.md`, including the complete date instead of a clipped value such as `2026-12`

**Checkpoint**: At this point, User Story 1 should be fully functional and testable independently

---

## Phase 4: User Story 2 - Conservar las acciones del visualizador (Priority: P2)

**Goal**: Keep paginate, export, print, and close working on the enlarged viewer

**Independent Test**: With the enlarged viewer open, paginate if needed, export or print, then close and return to the acta form without losing context

### Implementation for User Story 2

- [x] T011 [US2] Confirm `ReportViewer1` in `Vista/Acta_entrega.aspx` still exposes pagination, export, and print after the layout change
- [x] T012 [P] [US2] Confirm `btncerrarimprime_Click` in `Vista/Acta_entrega.aspx.cs` still hides `Imprime` and returns to the acta form
- [ ] T013 [US2] Manually verify User Story 2 with scenario V2 in `specs/001-expand-acta-viewer/quickstart.md`

**Checkpoint**: At this point, User Stories 1 AND 2 should both work independently

---

## Phase 5: User Story 3 - Mantener usable la vista en pantallas menores (Priority: P3)

**Goal**: Keep the acta readable when the browser window is narrower than the document

**Independent Test**: Narrow the browser, open the viewer, and confirm the full acta can still be reached by available space or scrolling

### Implementation for User Story 3

- [x] T014 [US3] Add narrow-window overflow rules for the print viewer in `Vista/Acta_entrega.aspx` so content is not left inaccessible
- [ ] T015 [US3] Manually verify User Story 3 with scenario V3 in `specs/001-expand-acta-viewer/quickstart.md`

**Checkpoint**: All user stories should now be independently functional

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Non-regression, publish source, and rollback readiness

- [x] T016 Confirm `Vista/actas.rdlc`, `Vista/Baja_Activos.aspx`, `Vista/List_Novedades.aspx`, `Vista/Acta_ent.aspx`, `Vista/act_Mant.aspx`, and `Vista/JobDelivery.aspx` were not changed
- [ ] T017 Confirm other dialogs on `Vista/Acta_entrega.aspx` still open and close as before, per scenario V4 in `specs/001-expand-acta-viewer/quickstart.md`
- [ ] T018 Run the full validation in `specs/001-expand-acta-viewer/quickstart.md` on the running site after publishing from `Vista/Acta_entrega.aspx`, not only from `publish_web`
- [x] T019 Confirm rollback remains: restore the previous `Vista/Acta_entrega.aspx` and republish, with no database or IIS changes

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3+)**: All depend on Foundational phase completion
  - US1 is the MVP and should land first because US2 and US3 verify the enlarged viewer
  - US2 can start after US1 layout exists
  - US3 can start after US1 layout exists
- **Polish (Final Phase)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P2)**: Depends on US1 viewer layout; independently testable by using print/export/close
- **User Story 3 (P3)**: Depends on US1 viewer layout; independently testable by narrowing the window

### Within Each User Story

- Layout markup before viewer sizing
- Viewer sizing before manual verification
- Story complete before moving to next priority

### Parallel Opportunities

- T012 can run in parallel with T011 because it inspects `Vista/Acta_entrega.aspx.cs` while T011 inspects `Vista/Acta_entrega.aspx`
- Most other tasks touch `Vista/Acta_entrega.aspx` and should stay sequential

---

## Parallel Example: User Story 2

```bash
# After US1 layout is in place:
Task: "T011 [US2] Confirm ReportViewer1 in Vista/Acta_entrega.aspx still exposes pagination, export, and print"
Task: "T012 [P] [US2] Confirm btncerrarimprime_Click in Vista/Acta_entrega.aspx.cs still hides Imprime"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Test User Story 1 independently with quickstart V1
5. Deploy/demo if the acta is fully readable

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
- Commit after each task or logical group only if the user asks
