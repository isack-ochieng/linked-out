# Linkeout database

The first migration targets **PostgreSQL 13 or later** and creates the initial relational model for accounts, companies, employment claims, reviews, review dimensions, company responses, reports and moderation events.

Apply it to a development database:

```bash
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f db/migrations/001_initial_schema.sql
```

The composite foreign key on `reviews` ensures that the review author and company match the linked employment claim. The C API must still authorize every operation and must never return private employment-claim fields or verification evidence references in public responses.

The schema is an initial product model, not a complete production data-governance implementation. Before launch, add migration tracking, backup/restore procedures, access roles, retention/deletion workflows and a reviewed plan for personally identifiable information.
