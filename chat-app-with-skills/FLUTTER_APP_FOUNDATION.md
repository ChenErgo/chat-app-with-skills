# Flutter App Foundation (v1)

## 1. Decisions
- State management: Riverpod
- Routing: go_router
- Networking: dio + interceptors
- Storage: shared_preferences + flutter_secure_storage

## 2. Project Structure
- lib/app (entry, router, themes)
- lib/features (feature modules)
- lib/data (api clients, repositories)
- lib/domain (entities, use cases)
- lib/ui (shared widgets)
- lib/core (constants, utilities)

## 3. Setup Steps
- Create dev/prod flavors with base URLs
- Implement HTTP client with token injection
- Implement refresh token flow on 401
- Implement WebSocket client lifecycle

## 4. Output Checklist
- App boots on iOS/Android
- Health endpoint reachable
- Token storage and refresh wired
