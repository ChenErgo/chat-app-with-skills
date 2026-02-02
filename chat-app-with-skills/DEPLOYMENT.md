# Deployment (v1)

## 1. Build & Run (Docker)
- Ensure `.env` exists (see `.env.example`)
- Start stack:
  - `docker compose -f deploy/docker-compose.prod.yml up -d --build`
- Apply schema:
  - `scripts/bootstrap_db.sh`

## 2. Ports
- Nginx: 80
- Backend: 8080 (internal)
- MySQL: 3306
- Redis: 6379

## 3. WebSocket
- Endpoint: `/ws`
- Nginx config in `deploy/nginx.conf`

## 4. Media Storage
- Host volume: `./data/media`
- App config: `APP_MEDIA_BASE_PATH=/data/media`

## 5. Notes
- Set `APP_JWT_SECRET` in production (>=32 bytes).
- For HTTPS, terminate TLS at Nginx or external load balancer.
- For iOS/Android, point API base URL to your public domain.
