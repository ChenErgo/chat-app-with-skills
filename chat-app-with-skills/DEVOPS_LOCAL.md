# DevOps Local (v1)

## 1. docker-compose
- MySQL 8 with volume
- Redis 7 with persistence

## 2. Environment
- .env with DB and Redis settings

## 3. Runbook
1) Start docker-compose (`scripts/local-up.sh`)
2) Run schema (`scripts/bootstrap_db.sh`)
3) Start backend (local profile)
4) Verify /actuator/health

## 4. Observability
- Actuator health: `/actuator/health`
- Metrics: `/actuator/metrics` (local only)
- Logs: check stdout; add log rotation in prod
- Capacity planning: see `OPS_CAPACITY.md`

## 4. Testing
- Backend: `mvn test` (run in backend/)
- Flutter: `flutter test` (run in flutter/)
- Unified: `scripts/run-tests.sh`

## 6. Output Checklist
- docker-compose.yml and .env.example
- Schema initialized
- Seed data optional
