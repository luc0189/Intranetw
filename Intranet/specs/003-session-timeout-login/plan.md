# Implementation Plan: Cerrar sesión vencida hacia el login

**Branch**: `003-session-timeout-login` | **Date**: 2026-12-23 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/003-session-timeout-login/spec.md`

**Note**: This template is filled in by the `/speckit-plan` command; its definition describes the execution workflow.

## Summary

Cuando la sesión vence por inactividad, varias pantallas internas leen
datos de sesión vacíos y muestran una excepción no controlada. El caso
reportado ocurre en Actas de Entrega, pero el master principal valida
tarde y no cubre postbacks ni páginas sin ese master. El enfoque es
agregar un control único en `Global.asax` que, antes de ejecutar la
pantalla, cierre la sesión inválida y redirija a `Login.aspx`. Se conserva
el login actual y el tiempo de inactividad de 20 minutos.

## Technical Context

**Language/Version**: C# / ASP.NET Web Forms, .NET Framework 4.8

**Primary Dependencies**: Sesión ASP.NET ya usada por `Login.aspx` y las
pantallas internas; masters existentes, en especial `Vista/Main.Master`

**Storage**: N/A for this feature; no database schema or query changes

**Testing**: Manual verification on the running site; no UI automation suite

**Target Platform**: IIS, Intranet application pool with 32-bit enabled

**Project Type**: Web application (existing Web Forms intranet)

**Performance Goals**: Expired-session requests reach login in the same
interaction; a valid session continues without extra login prompts

**Constraints**: Keep current login and 20-minute inactivity timeout; do
not hide unrelated errors; do not put secrets in new files; source of
truth is the project, not `publish_web`. This change requires compiling
`Intranet.dll` and publishing `Global.asax`.

**Scale/Scope**: Application-wide session gate for authenticated pages;
Actas de Entrega is the reported example, not the only screen

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | Notes |
|-----------|--------|-------|
| I. Preserve Operational Behavior | PASS | Login, session keys, and profile routing stay; expired sessions now reach login instead of an error page |
| II. Stay on the Current Stack | PASS | Remains Web Forms 4.8 on IIS with a 32-bit pool |
| III. Protect Data Access Boundaries | PASS | No new queries; connection secrets stay out of specs and new source |
| IV. Session and Credential Safety | PASS | Internal pages require a valid user and company session before showing data |
| V. Prefer Local, Reversible Changes | PASS | One application gate plus a small master check; rollback is previous DLL and removing `Global.asax` |
| Runtime: session and config | PASS | `sessionState timeout="20"` stays; ReportViewer handlers stay registered |
| Runtime: publish from source | PASS | Compile from the project and publish `Global.asax` with `Intranet.dll` |

Post-design re-check: PASS. Research kept a single pre-page session gate,
left unrelated errors visible, and preserved the current login flow.

## Project Structure

### Documentation (this feature)

```text
specs/003-session-timeout-login/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── session-timeout.md
└── tasks.md             # created later by /speckit-tasks
```

### Source Code (repository root)

```text
Global.asax                 # new application entry; session gate
Global.asax.cs              # close invalid session and redirect to Login.aspx
Intranet.csproj             # include the new Global.asax files
Login.aspx                  # remains public; authentication flow unchanged
Vista/Main.Master.cs        # keep current session-ended notice; also check postbacks
Vista/Acta_entrega.aspx.cs  # no page-only fix; covered by the application gate
Web.config                  # timeout and handlers unchanged
```

**Structure Decision**: Existing Web Forms application. The session gate
lives in new `Global.asax` / `Global.asax.cs` because the project has no
application class today. `Login.aspx` stays reachable. Internal pages are
not rewritten one by one.

## Implementation approach

1. Add `Global.asax` and `Global.asax.cs`, and register them in
   `Intranet.csproj`.
2. Before an internal page runs, require non-empty user and company
   session values.
3. If the session is invalid, clear it, abandon it, and redirect to
   `Login.aspx`.
4. Allow `Login.aspx`, static files, and the ReportViewer handler to
   continue without that gate.
5. Keep `Vista/Main.Master.cs` session-ended notice, and apply that check
   on postbacks too.
6. Do not change `sessionState timeout="20"`, login authentication, or
   unrelated page logic.
7. Compile locally, publish `Global.asax` and `bin/Intranet.dll`, then
   verify with [quickstart.md](./quickstart.md).

## Rollback

Remove `Global.asax` from the IIS site and restore the previous
`bin/Intranet.dll`. No database rollback is required. Session timeout
must remain 20 minutes.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No constitution violations.
