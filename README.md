# Ascend

Engineering student career-growth ecosystem. Helps students discover internships,
hackathons, certifications, notes, PYQs, senior experiences, and career opportunities.

## Architecture

Clean Architecture + Feature-First. Dependencies point inward only:
`presentation -> domain <- data`. The domain layer has no Firebase imports, so the
backend can be swapped (e.g. to FastAPI/Postgres) without rewriting business logic.

The Flutter client is treated as **fully untrusted**. All authorization, role checks,
and privileged writes are enforced server-side via Firestore Security Rules and Cloud
Functions. Roles live in **Firebase Auth custom claims**, never in client-editable
documents.

### Layers
- `core/`      cross-cutting: config, router, theme, error, network, di
- `services/`  Firebase wrappers: auth, firestore, storage, messaging, functions, logging
- `shared/`    reusable widgets, validators, models
- `features/`  vertical slices, each with `data` / `domain` / `presentation`

### Roles (RBAC via custom claims)
`student` (default) < `moderator` < `admin` < `superadmin`

## Roadmap
1. Architecture & security model
2. Authentication (this scaffold)
3. Onboarding
4. Opportunities
5. Notes + PYQs
6. Profile
7. Admin panel + Cloud Functions
8. Hardening (obfuscation, App Check, monitoring)
