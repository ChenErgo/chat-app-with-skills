# Release Checklist (v1)

## 1. Config & Secrets
- Set `app.jwt.secret` (>=32 bytes)
- Set DB/Redis credentials and network policies
- Configure `app.media.base-path`
- Configure `app.push.provider` and FCM credentials (if used)

## 2. Database
- Apply `DB_SCHEMA.sql` (or migrations)
- Verify indexes on `message`, `conversation_member`, `feed_inbox`
- Backup plan and restore test

## 3. Runtime
- JDK 21 runtime image
- JVM memory/GC flags sized to peak QPS
- WS reverse proxy timeouts (Nginx) >= 75s
- Deploy stack: `deploy/docker-compose.prod.yml`

## 4. Observability
- Enable actuator endpoints (health/metrics)
- Log rotation & retention
- Alerts: error rate, WS disconnect spikes, DB slow queries

## 5. Data Retention
- Verify cleanup job schedules (sessions/receipts/feed inbox)
- Confirm offline retention window and recall window

## 6. Mobile
- iOS/Android push certificates configured
- App versioning & store metadata ready
- Privacy policy + permissions strings updated
