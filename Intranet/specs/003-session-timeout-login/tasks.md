# Tasks: Cerrar sesión vencida hacia el login

**Input**: Design documents from `/specs/003-session-timeout-login/`

**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/

**Tests**: No automated tests requested. Verification is manual with `specs/003-session-timeout-login/quickstart.md`.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- Application gate: `Global.asax`, `Global.asax.cs`
- Project file: `Intranet.csproj`
- Public login: `Login.aspx`, `Login.aspx.cs`
- Main master: `Vista/Main.Master.cs`
- Reported internal page: `Vista/Acta_entrega.aspx.cs`
- Session timeout (do not change): `Web.config`
- Deployment copies (do not use as the only fix): `publish_web/Global.asax`, `publish_web/bin/Intranet.dll`

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Confirm the current session-expiry failure and the files this feature may touch

- [X] T001 Review `specs/003-session-timeout-login/spec.md`, `plan.md`, `research.md`, `data-model.md`, and `contracts/session-timeout.md` and confirm the change covers expired sessions for the whole authenticated Intranet, not only Actas de Entrega
- [X] T002 Record that the project currently has no `Global.asax`, that `Web.config` uses `sessionState timeout="20"`, and that `Vista/Main.Master.cs` checks `Session["USUARIO"]` and `Session["BD"]` only when `!Page.IsPostBack`
- [X] T003 Confirm `Login.aspx` / `Login.aspx.cs` remain the public entry and that `Vista/Acta_entrega.aspx.cs` currently reads session values in `Page_Load` through `llenapersonas()` before the master check runs

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Add the application entry point and keep timeout, login, and handlers unchanged before story work

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [X] T004 Create `Global.asax` as the application entry for the session gate
- [X] T005 [P] Create `Global.asax.cs` with the application class skeleton used by `Global.asax`
- [X] T006 Register `Global.asax` and `Global.asax.cs` in `Intranet.csproj`
- [X] T007 Confirm `Web.config` keeps `sessionState timeout="20"`, ReportViewer handlers, and existing connection settings unchanged

**Checkpoint**: Foundation ready - user story implementation can now begin

---

## Phase 3: User Story 1 - Volver al login cuando la sesión vence (Priority: P1) 🎯 MVP

**Goal**: When the session is expired or incomplete, send the user to login instead of showing the server error page

**Independent Test**: Sign in, let the session expire, open or reload Actas de Entrega or another internal page, and confirm login appears with no server error page

### Implementation for User Story 1

- [X] T008 [US1] In `Global.asax.cs`, treat an internal session as valid only when "Una sesión interna es válida solo si usuario y empresa existen y no están vacíos." and apply "Si falta el usuario o la empresa, la sesión se trata como no válida."
- [X] T009 [US1] In `Global.asax.cs`, run that check before internal page execution and redirect invalid sessions to `Login.aspx` so `Vista/Acta_entrega.aspx.cs` never reads an empty company value
- [X] T010 [US1] In `Global.asax.cs`, allow `Login.aspx`, static files, and `Reserved.ReportViewerWebControl.axd` to continue, honoring "El login puede abrirse sin una sesión válida."
- [X] T011 [US1] Confirm the gate in `Global.asax.cs` also covers internal pages that do not use `Vista/Main.Master`, such as `Vista/Sistema/Consultor.aspx`
- [X] T012 [US1] Keep unrelated failures visible: do not send every unhandled error from `Global.asax.cs` to `Login.aspx`
- [ ] T013 [US1] Manually verify User Story 1 with scenarios V2, V3, and V5 in `specs/003-session-timeout-login/quickstart.md`

**Checkpoint**: At this point, User Story 1 should be fully functional and testable independently

---

## Phase 4: User Story 2 - Dejar la sesión realmente cerrada (Priority: P2)

**Goal**: After expiry, close the session so Back or reload cannot show internal data

**Independent Test**: Cause expiry, reach login, then use Back or reopen an internal URL and confirm login is required again

### Implementation for User Story 2

- [X] T014 [US2] In `Global.asax.cs`, clear session values and abandon the session before redirecting an invalid session to `Login.aspx`
- [X] T015 [US2] Confirm an invalid session in `Global.asax.cs` cannot continue into internal pages, honoring "Una sesión no válida no puede usarse para leer ni modificar datos internos."
- [ ] T016 [US2] Manually verify User Story 2 with scenario V4 in `specs/003-session-timeout-login/quickstart.md`

**Checkpoint**: At this point, User Stories 1 AND 2 should both work independently

---

## Phase 5: User Story 3 - Seguir trabajando con normalidad si la sesión sigue activa (Priority: P3)

**Goal**: Keep current login and internal-page behavior while the session remains valid

**Independent Test**: Sign in and open Actas de Entrega without waiting for expiry; work continues and login is not requested again

### Implementation for User Story 3

- [X] T017 [US3] In `Global.asax.cs`, let requests with a valid user and company session continue to internal pages such as `Vista/Acta_entrega.aspx`
- [X] T018 [P] [US3] Confirm `Login.aspx.cs` still authenticates with the current user, password, and company flow and still stores the existing session keys
- [X] T019 [US3] Update `Vista/Main.Master.cs` so the current "Se ha terminado su sesión" check also runs on postbacks, while keeping `Global.asax.cs` as the primary gate
- [ ] T020 [US3] Manually verify User Story 3 with scenario V1 in `specs/003-session-timeout-login/quickstart.md`

**Checkpoint**: All user stories should now be independently functional

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Compile, publish from source, non-regression, and rollback readiness

- [X] T021 Confirm `Web.config` still has `sessionState timeout="20"` and that `Login.aspx` remains reachable without a valid session
- [X] T022 Compile `Intranet.csproj` locally so `Global.asax.cs` is included in `bin/Intranet.dll`
- [ ] T023 Run the full validation in `specs/003-session-timeout-login/quickstart.md` on the running site after publishing `Global.asax` and `bin/Intranet.dll` from the project, not only from `publish_web`
- [X] T024 Confirm rollback remains: remove `Global.asax` from the IIS site and restore the previous `bin/Intranet.dll`, with no database change and with session timeout still 20 minutes

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3+)**: All depend on Foundational phase completion
  - US1 is the MVP and should land first because it creates the login redirect
  - US2 depends on the US1 gate; it adds the real session close
  - US3 depends on the US1 gate; it proves valid sessions still work
- **Polish (Final Phase)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P2)**: Depends on US1 redirect existing; independently testable with Back/reload after login
- **User Story 3 (P3)**: Depends on US1 gate existing; independently testable with a still-valid session

### Within Each User Story

- Create `Global.asax` files before registering them in `Intranet.csproj`
- Session validity check before redirect
- Redirect before manual verification
- Story complete before moving to next priority

### Parallel Opportunities

- T005 can run in parallel with T004 because `Global.asax.cs` and `Global.asax` are different files
- T018 can run in parallel with T017 because it inspects `Login.aspx.cs` while T017 changes `Global.asax.cs`
- Most other tasks touch `Global.asax.cs` and should stay sequential

---

## Parallel Example: User Story 3

```bash
# After the US1 gate exists:
Task: "T017 [US3] In Global.asax.cs, let requests with a valid user and company session continue"
Task: "T018 [P] [US3] Confirm Login.aspx.cs still authenticates with the current flow"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Test User Story 1 independently with quickstart V2, V3, and V5
5. Deploy/demo if expired sessions reach login instead of the error page

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready
2. Add User Story 1 → Test independently → Deploy/Demo (MVP)
3. Add User Story 2 → Test independently → Deploy/Demo
4. Add User Story 3 → Test independently → Deploy/Demo
5. Finish polish and full quickstart validation

### Parallel Team Strategy

This feature is a small application-wide gate. One implementer should own `Global.asax.cs`. A second person can verify `Login.aspx.cs` during US3.

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Do not edit `publish_web` as the only copy of the fix
- Do not change `sessionState timeout="20"`
- Do not put connection secrets in new source files
- Publishing requires `Global.asax` and a rebuilt `bin/Intranet.dll`; copying only an `.aspx` is not enough
- Commit after each task or logical group only if the user asks
