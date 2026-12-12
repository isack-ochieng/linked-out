# Linkeout — System Architecture

## High-level design

```text
┌──────────────────────────────┐
│ Android application          │
│ Java · Android SDK · XML     │
└──────────────┬───────────────┘
               │ HTTPS / JSON
               ▼
┌──────────────────────────────┐
│ C API                        │
│ C17 · libmicrohttpd           │
│ Authentication, validation, │
│ orchestration and persistence│
└──────────┬───────────┬───────┘
           │           │
           │           ▼
           │   ┌─────────────────────────┐
           │   │ Prolog policy service   │
           │   │ SWI-Prolog · HTTP/JSON  │
           │   │ Eligibility and rules   │
           │   └─────────────────────────┘
           ▼
┌──────────────────────────────┐
│ PostgreSQL                   │
│ Product records and audit    │
└──────────────────────────────┘
```

The diagram is the intended service topology. The current starter code runs the C and Prolog health endpoints independently; the C-to-Prolog call and C-to-PostgreSQL data layer are not wired yet.

## Technology boundaries

### Android — Java

The Android app is a native Java application. It owns presentation, navigation, local UI state and calls to the public API. It must not contain business rules that are authoritative for the server.

### C API — C17

The C service is the public backend boundary. It will own:

- Authentication and authorization.
- Input validation and rate limiting.
- Company, employment-claim, review and report workflows.
- Calling the Prolog policy service.
- PostgreSQL reads and writes.
- Consistent HTTP errors and audit events.

The initial service only exposes a health endpoint. Do not treat it as a complete API.

### Policy engine — SWI-Prolog

The Prolog service owns explicit, testable policy decisions, such as whether a submission may proceed to human moderation or must be held for verification.

It does not determine whether a subjective experience is true, and it must not autonomously publish or permanently reject sensitive allegations.

### Persistence — PostgreSQL

PostgreSQL stores accounts, companies, employment claims, reviews, ratings, company responses, reports and moderation events. Verification evidence itself should live in private object storage; the database should contain only a protected reference and the minimum required metadata.

## Intended review-submission flow

1. The Android client submits a review to the C API over HTTPS.
2. The C API authenticates the account and validates the request.
3. The API loads the relevant employment-claim state.
4. The API sends a minimal policy input to Prolog.
5. Prolog returns a decision and machine-readable reason codes.
6. The API records the decision and queues eligible submissions for human moderation.
7. A moderator decides whether the review can be published, needs changes or should be rejected.
8. A published review may receive a company response and can still be reported or appealed.

## Service contracts

- Public client-to-API traffic: HTTPS with JSON.
- C-to-Prolog traffic: private service-to-service HTTP/JSON initially; use network isolation and authentication before deployment.
- C-to-PostgreSQL traffic: parameterized SQL through libpq.
- Timestamps: UTC.
- Identifiers: UUIDs.
- API errors: stable machine-readable codes; do not expose stack traces or private verification data.

## Security boundaries

- Never trust client-supplied employment verification status.
- Never expose private account identifiers or evidence references in public review responses.
- Apply authorization on every company, review and moderation operation.
- Use parameterized SQL.
- Keep secrets out of source control.
- Treat all review text as untrusted user content.
- Log moderation decisions without copying sensitive evidence into logs.

## Current implementation status

| Component | Current state |
| --- | --- |
| Android Java shell | Starter screen |
| C HTTP API | Health endpoint |
| Prolog policy service | Health + review-submission policy endpoint |
| Prolog tests | Initial unit tests |
| PostgreSQL | Initial schema migration |
| C ↔ Prolog integration | Not implemented |
| C ↔ PostgreSQL integration | Not implemented |
| Authentication and verification | Not implemented |
| Human moderation workflow | Product requirement; not implemented |
