# Tasks: Restaurar impresión del acta

**Input**: Design documents from `/specs/004-restore-acta-print/`

**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/

**Tests**: No automated tests requested. Verification is manual with `specs/004-restore-acta-print/quickstart.md`.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- Host master: `Vista/Main.Master`
- Acta page: `Vista/Acta_entrega.aspx`
- Unchanged code-behind: `Vista/Acta_entrega.aspx.cs`
- Unchanged print layout: `Vista/actas.rdlc`
- Unchanged handlers and session timeout: `Web.config`
- Unchanged session gate: `Global.asax`, `Global.asax.cs`
- Deployment copies (do not use as the only fix): `publish_web/Vista/Main.Master`, `publish_web/Vista/Acta_entrega.aspx`

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Confirm the current print-preview failure and the files this feature may touch

- [X] T001 Review `specs/004-restore-acta-print/spec.md`, `plan.md`, `research.md`, `data-model.md`, and `contracts/print-preview.md` and confirm the change restores the acta preview in `Vista/Acta_entrega.aspx` without changing other report pages
- [X] T002 Record that `Vista/Main.Master` has `<!DOCTYPE html>` and a real `<head>` with charset and viewport, but no `X-UA-Compatible` `IE=edge`, and that `ContentPlaceHolder ID="head"` sits after `</head>`
- [X] T003 [P] Record that `Vista/Acta_entrega.aspx` currently emits a nested `<head>` inside `ContentPlaceHolderID="head"`, and that the print viewer already uses the enlarged modal plus `ZoomMode="FullPage"`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Freeze files that must stay unchanged before story work

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [X] T004 Confirm `Vista/Acta_entrega.aspx.cs` stays unchanged, including `imprimir()` and `mostrarreporte()`
- [X] T005 [P] Confirm `Vista/actas.rdlc` stays unchanged so the official print layout is preserved
- [X] T006 [P] Confirm `Web.config` keeps ReportViewer handlers, `sessionState timeout="20"`, and existing connection settings unchanged
- [X] T007 Confirm `Global.asax` and `Global.asax.cs` stay unchanged so expired sessions still go to `Login.aspx`
- [X] T008 Confirm this feature will not move `ContentPlaceHolder ID="head"` in `Vista/Main.Master`

**Checkpoint**: Foundation ready - user story implementation can now begin

---

## Phase 3: User Story 1 - Ver el acta al imprimir (Priority: P1) 🎯 MVP

**Goal**: Imprimir shows the acta preview in a modern desktop browser instead of "Browser no es compatible"

**Independent Test**: Sign in, open an acta, click Imprimir, and confirm the acta document is visible with signatures and without the compatibility message

### Implementation for User Story 1

- [X] T009 [US1] In `Vista/Main.Master`, insert `<meta http-equiv="X-UA-Compatible" content="IE=edge">` as the first element inside the real `<head>`, before charset and CSS
- [X] T010 [P] [US1] In `Vista/Acta_entrega.aspx`, remove the nested `<head>...</head>` from the `head` content placeholder and leave the viewer markup in place
- [X] T011 [US1] Confirm `Vista/Acta_entrega.aspx` still exposes viewer Print and Export actions after the markup cleanup
- [ ] T012 [US1] Copy `Vista/Main.Master` and `Vista/Acta_entrega.aspx` to `C:\inetpub\wwwroot\publish_web\Vista\` and recycle app pool `intranet_`
- [ ] T013 [US1] Manually verify User Story 1 with scenario V1 in `specs/004-restore-acta-print/quickstart.md`

**Checkpoint**: At this point, User Story 1 should be fully functional and testable independently

---

## Phase 4: User Story 2 - Conservar el visor ampliado y el ajuste a pantalla (Priority: P2)

**Goal**: After the preview returns, the print dialog stays large and a one-item acta still fits without horizontal scrolling

**Independent Test**: Open Imprimir after the US1 fix and confirm the dialog remains near full screen and a one-item acta fits the visible width

### Implementation for User Story 2

- [X] T014 [US2] Confirm `Vista/Acta_entrega.aspx` still contains the enlarged `.acta-print-dialog` styles and `ZoomMode="FullPage"` on `ReportViewer1`
- [X] T015 [US2] Confirm `Vista/actas.rdlc` was not edited while restoring the preview
- [ ] T016 [US2] Manually verify User Story 2 with scenario V2 in `specs/004-restore-acta-print/quickstart.md`

**Checkpoint**: At this point, User Stories 1 AND 2 should both work independently

---

## Phase 5: User Story 3 - Seguir usando el resto de Actas de Entrega (Priority: P3)

**Goal**: Querying, opening, and closing actas still works, and an expired session still goes to login

**Independent Test**: Open Actas de Entrega, consult an acta, close Imprimir, and confirm the main page remains usable; with an expired session, login is required

### Implementation for User Story 3

- [ ] T017 [US3] Confirm consultar and abrir acta still work on `Vista/Acta_entrega.aspx` after the markup change
- [ ] T018 [US3] Confirm closing the Imprimir dialog on `Vista/Acta_entrega.aspx` returns to the acta form without error
- [X] T019 [US3] Confirm an expired session opening `Vista/Acta_entrega.aspx` still redirects to `Login.aspx` through `Global.asax.cs`
- [ ] T020 [US3] Manually verify User Story 3 with scenario V3 in `specs/004-restore-acta-print/quickstart.md`

**Checkpoint**: All user stories should now be independently functional

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Publish from source, run the full quickstart, and keep rollback ready

- [X] T021 Confirm source of truth remains `Vista/Main.Master` and `Vista/Acta_entrega.aspx`, not only `publish_web/Vista/Main.Master` and `publish_web/Vista/Acta_entrega.aspx`
- [ ] T022 Run the full validation in `specs/004-restore-acta-print/quickstart.md`, including repeated Imprimir openings from SC-001
- [X] T023 Record rollback steps from `specs/004-restore-acta-print/quickstart.md`: restore previous IIS copies of `Vista/Main.Master` and `Vista/Acta_entrega.aspx`, then recycle `intranet_`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3+)**: All depend on Foundational phase completion
  - Sequential order is preferred: P1 → P2 → P3, because US2 and US3 verify the restored preview
- **Polish (Final Phase)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P2)**: Depends on US1 preview being visible; independently testable once Imprimir shows the acta
- **User Story 3 (P3)**: Depends on US1 dialog still opening; independently testable for query, close, and session

### Within Each User Story

- Core markup before publish
- Publish before live verification
- Story complete before moving to next priority

### Parallel Opportunities

- T002 and T003 can run in parallel
- T005 and T006 can run in parallel
- T009 and T010 can run in parallel (different files)

---

## Parallel Example: User Story 1

```bash
# After foundational checks, edit both markup files together:
Task: "In Vista/Main.Master, insert IE=edge as the first element inside the real head"
Task: "In Vista/Acta_entrega.aspx, remove the nested head from the head content placeholder"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL - blocks all stories)
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Test User Story 1 independently with V1
5. Copy `Vista/Main.Master` and `Vista/Acta_entrega.aspx` to IIS if the preview is restored

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready
2. Add User Story 1 → Test independently → Deploy/Demo (MVP!)
3. Add User Story 2 → Test independently → Deploy/Demo
4. Add User Story 3 → Test independently → Deploy/Demo
5. Each story adds value without breaking previous stories

### Parallel Team Strategy

This feature is small and markup-local. One implementer can do T009 and T010 together, then publish and verify.

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Do not change `Vista/actas.rdlc`, `Web.config`, or the session gate
- Prefer copying `.Master` and `.aspx` because the server still cannot compile this project
- Avoid unrelated edits already present in `Vista/Main.Master`
