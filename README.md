# Linked Out

**Someone in facebook posted a challange for someone to build this.**
**I responded**

Linkedout is a workplace-experience platform where people can share what it was actually like to work with an organisation. It is intended to help people make better-informed career decisions through first-hand experiences—not company advertising.

The product is not designed to be a complaint wall. Credibility, privacy, fair moderation and a meaningful right of reply are core product requirements.

## Engineering experiment

This project deliberately uses three different programming paradigms:

| Area | Technology | Why it is here |
| --- | --- | --- |
| Android app | **Java** | Native Android development using the Android SDK and XML views |
| HTTP API | **C17** | Low-level service development, explicit resource management and HTTP handling |
| Policy engine | **SWI-Prolog** | Expressing eligibility and moderation rules as facts and logical decisions |
| Persistence | **PostgreSQL** | Relational storage, constraints and auditable records |

The C API is the system boundary. It will own authentication, request validation, persistence and orchestration. The Prolog service will make explicit policy decisions; it will not decide whether a person's account of their experience is objectively true.

## Repository layout

```text
apps/
  android/             Native Java Android application
services/
  c-api/               C HTTP API service
  prolog/               SWI-Prolog policy service and tests
db/
  migrations/           PostgreSQL schema migrations
docs/
  PRODUCT_BRIEF.md
  ARCHITECTURE.md
  TRUST_AND_SAFETY.md
```

## Current foundation

The repository currently contains the project structure, an Android starter screen, a C health endpoint, a Prolog policy endpoint with unit tests, and an initial database migration.

These are foundations, not a production-ready platform. In particular, authentication, C-to-Prolog orchestration, database access from the API, employment verification workflows, moderation tooling and release automation still need implementation.

## Local development

The recommended Windows development path for the C service is **WSL 2 with Ubuntu**. Android Studio can open `apps/android` directly on Windows.

### 1. C API (Ubuntu / WSL 2)

Install the required packages:

```bash
sudo apt update
sudo apt install -y build-essential cmake pkg-config libmicrohttpd-dev
```

Build and run:

```bash
cd services/c-api
cmake -S . -B build
cmake --build build
./build/linkeout-api
```

The service listens on port `8080`. Check it with:

```bash
curl http://localhost:8080/health
```

### 2. Prolog policy service

Install SWI-Prolog, then run the policy tests:

```bash
cd services/prolog
swipl -q -s review_policy_tests.pl -g run_tests -t halt
```

Start the HTTP service on port `8081`:

```bash
swipl -q -s server.pl -- 8081
```

Check its health:

```bash
curl http://localhost:8081/health
```

Submit a policy decision:

```bash
curl -X POST http://localhost:8081/v1/policies/review-submission \
  -H "Content-Type: application/json" \
  -d '{"account_status":"active","employment_verification":"verified","content_screening":"clear"}'
```

The expected decision is `eligible_for_moderation`. This is **not** automatic publication: a human moderation step remains part of the intended workflow.

### 3. Android application

Open `apps/android` in Android Studio, install the Android SDK platform required by the Gradle configuration, sync the project and run the `app` configuration on an emulator or device.

The Android project is Java-only. Do not convert it to Kotlin as part of this experiment.

## Product principles

1. First-hand workplace experiences, not anonymous rumour.
2. Public anonymity may be supported, but employment verification must be meaningful and protected.
3. Verification confirms an employment relationship; it does not certify that every statement in a review is true.
4. Reviews must go through moderation before publication.
5. Companies need a fair right of reply.
6. Users need reporting, appeal and correction paths.
7. Private identity and verification evidence must never be exposed on public company or review pages.

See [the product brief](docs/PRODUCT_BRIEF.md), [architecture](docs/ARCHITECTURE.md) and [trust and safety principles](docs/TRUST_AND_SAFETY.md) before expanding the implementation.
