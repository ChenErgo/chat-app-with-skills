---
name: devops-local
description: Local development and integration setup for chat app using docker-compose for MySQL and Redis plus basic observability. Use when creating local env, seed data, or runbooks for backend services.
---

# DevOps Local

## Overview
Provide local infrastructure and runbook for backend development.

## docker-compose services
- MySQL with volume and init scripts.
- Redis with persistence enabled.
- Optional admin tools (redis-insight, phpmyadmin).

## Runbook
- Create `.env` with DB and Redis settings.
- Start services, run migrations, seed data.
- Verify health endpoints and connectivity.

## Output checklist
- `docker-compose.yml` and `.env.example`.
- Local database schema initialized.
- Quick start steps documented.


## References
Use these when deeper details are needed.
- `references/docker-compose.md`: docker-compose template
- `references/env-example.md`: Local env sample
- `references/runbook.md`: Local runbook
- `references/seed-data.md`: Seed data notes
