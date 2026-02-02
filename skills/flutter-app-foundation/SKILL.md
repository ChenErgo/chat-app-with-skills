---
name: flutter-app-foundation
description: Flutter app foundation for iOS/Android with routing, state management, networking, local storage, and environment configs. Use when bootstrapping the Flutter project or setting app-wide architecture conventions.
---

# Flutter App Foundation

## Overview
Create a clean Flutter app base with networking, state, routing, and storage.

## Decisions
- Choose state management (Riverpod recommended; Bloc acceptable).
- Choose routing (go_router recommended).
- Choose networking (dio + interceptor).
- Choose storage (shared_preferences + flutter_secure_storage).

## Project structure
- `lib/app` (app entry, themes, router)
- `lib/features` (feature modules)
- `lib/data` (api clients, repositories)
- `lib/domain` (entities, use cases)
- `lib/ui` (shared widgets)

## Setup steps
- Create flavor configs (dev/prod) with base URLs.
- Add env loading and build flavors for iOS/Android.
- Implement HTTP client with auth token injection.
- Implement WebSocket client for chat.

## Output checklist
- App boots on iOS and Android.
- Network layer can call backend health endpoint.
- Token storage and refresh hooks are wired.


## References
Use these when deeper details are needed.
- `references/project-structure.md`: Folder structure
- `references/env-flavors.md`: Env and flavor rules
- `references/network-stack.md`: Network client setup
- `references/storage-security.md`: Token storage rules
- `references/websocket-client.md`: WS client lifecycle
