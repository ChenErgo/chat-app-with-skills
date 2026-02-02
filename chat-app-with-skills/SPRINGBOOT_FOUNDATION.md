# Spring Boot 3 Foundation Plan

## 1. Runtime and Layout
- Java: JDK 21 (LTS)

## 2. Project Layout (modular monolith)
```
backend/
  app/                  # application entry
  domain/               # domain entities, value objects
  application/          # services, use cases
  infrastructure/       # db, redis, external clients
  api/                  # controllers, request/response
  common/               # error codes, utils, constants
```

## 3. Dependencies (Maven/Gradle)
- spring-boot-starter-web
- spring-boot-starter-validation
- spring-boot-starter-actuator
- mybatis-plus-boot-starter
- mysql-connector-j
- spring-boot-starter-data-redis
- jackson-databind
- lombok (optional)

## 4. Config Profiles
- application.yml (defaults)
- application-local.yml
- application-dev.yml
- application-prod.yml

### Required keys
- server.port
- spring.datasource.*
- spring.data.redis.*
- app.jwt.*
- app.media.base-path
- app.ws.heartbeat-interval

## 5. Error Handling
### Error response schema
```
{
  "code": "AUTH_001",
  "message": "Invalid credentials",
  "request_id": "..."
}
```

### Error code format
- MODULE_CODE (e.g., AUTH_001, MSG_004)

## 6. Logging and Tracing
- Include request_id in all logs
- Include user_id and device_id when available
- Log at INFO for business events, WARN for user errors, ERROR for system failures

## 7. Persistence Baseline
- MyBatis Plus global config
- Base entity fields: id, created_at, updated_at, deleted
- Mapper scanning and transaction management

## 8. Health and Metrics
- /health endpoint (actuator)
- Basic metrics: request count, error rate, latency

## 9. Output Checklist
- Bootable app with /health
- MySQL + Redis connectivity verified in local profile
- Global exception handler and error schema enforced
