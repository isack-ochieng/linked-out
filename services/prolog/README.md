# Linkeout Prolog Policy Service

This service expresses review-submission rules as Prolog predicates. It is intentionally separate from the C API so the rules can be tested independently.

## Requirements

Install SWI-Prolog. The repository is initially developed against the SWI-Prolog 11.0 stable series.

## Run the policy tests

```bash
swipl -q -s review_policy_tests.pl -g run_tests -t halt
```

## Start the HTTP service

```bash
swipl -q -s server.pl -- 8081
```

Health check:

```bash
curl http://localhost:8081/health
```

Policy request:

```bash
curl -X POST http://localhost:8081/v1/policies/review-submission \
  -H "Content-Type: application/json" \
  -d '{"account_status":"active","employment_verification":"verified","content_screening":"clear"}'
```

## Decision semantics

- `eligible_for_moderation`: may enter the human moderation queue; never means auto-publish.
- `verification_required`: hold until employment verification is complete.
- `needs_human_review`: insufficient or flagged input requires a human decision.
- `blocked`: the account is not active.

The initial endpoint is a local development service. Authentication, request limits and service-to-service protection must be added before deployment.
