---
name: springboot3-foundation
description: Bootstrap and standardize the Spring Boot 3 backend foundation for the chat app using MyBatis Plus, Redis, and MySQL. Use when creating the base project, configuration, error handling, logging, validation, or shared infrastructure modules.
---

# Spring Boot 3 Foundation

## Overview
Create a consistent backend base with configuration, persistence, cache, validation, and observability.

## Workflow
### 1) Scaffold project
- Create a multi-module or single-module structure; keep domain, application, infrastructure, and api layers.
- Add dependencies: spring-boot-starter-web, validation, actuator, mybatis-plus-boot-starter, mysql-connector-j, spring-data-redis, jackson, lombok (optional).
- Decide build tool (Maven/Gradle) and Java 17.

### 2) Standardize configuration
- Define `application.yml` profiles: local, dev, prod.
- Add config classes for datasource, redis, thread pools, and timeouts.
- Add centralized JSON config (date format, null handling).

### 3) Define base packages and conventions
- Use `controller`, `service`, `mapper`, `domain`, `dto`, `vo`, `config`, `infra`.
- Enforce DTO validation with `@Valid` and fail-fast rules.
- Define API response envelope and error codes.

### 4) Add persistence base
- Configure MyBatis Plus global settings, id strategy, and logical delete.
- Define base entity fields: id, created_at, updated_at, deleted.
- Add mapper scanning and transaction management.

### 5) Add cross-cutting concerns
- Add global exception handler and error mapping.
- Add request logging with request id and user id when available.
- Add rate limiting hooks (to be implemented in auth skill).
- Add health endpoints and metrics.

## Output checklist
- Bootable app with `GET /health` and a sample controller.
- Consistent error response schema.
- Working MySQL and Redis connectivity in local profile.


## References
Use these when deeper details are needed.
- `references/dependencies.md`: Dependency list
- `references/config-conventions.md`: Config keys and profiles
- `references/error-codes.md`: Error code format
- `references/logging-tracing.md`: Logging/tracing rules
- `references/package-layout.md`: Package structure
