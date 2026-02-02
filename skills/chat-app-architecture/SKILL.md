---
name: chat-app-architecture
description: Architecture and system design for a production chat app with Spring Boot 3 + MyBatis Plus + Redis + MySQL backend and Flutter iOS/Android client. Use when defining requirements, domain model, service boundaries, API contracts, data flows, non-functional requirements, or milestone plan.
---

# Chat App Architecture

## Overview
Define end-to-end architecture for chat, group chat, feed, profile center, media, and notifications with production-grade requirements.

## Workflow
### 1) Confirm scope and NFR
- List features: 1:1 chat, group chat, feed, profile, media, search, notifications.
- Define scale assumptions: DAU, peak concurrent connections, message QPS, media volume.
- Set targets: p95 latency, message delivery SLA, offline retention, max recall window.
- Define compliance constraints (data residency, retention, audit).

### 2) Build domain model
- Define entities: User, Device, Session, Friend, Conversation, Message, Group, FeedPost, FeedComment, FeedLike, Media.
- Define ownership and lifecycle for each entity.
- Define IDs (snowflake or ULID) and time sources.

### 3) Define backend modules
- Split into services or modules: Auth, User, Relationship, Messaging, Group, Feed, Media, Notification, Admin.
- Define module APIs and data ownership boundaries.
- Decide sync vs async boundaries; identify background jobs.

### 4) Define data flows
- Message send flow: client -> server -> persist -> fanout -> ack.
- Read/receipt flow: client -> server -> persist -> notify.
- Feed publish flow: persist -> fanout on write -> inbox update.
- Media upload flow: upload -> store original -> process variants -> persist metadata.

### 5) Define API contracts
- Draft REST endpoints and WebSocket events.
- Define error codes and idempotency keys.
- Define pagination and cursor conventions.

### 6) Plan delivery
- Define milestones by skill sequence.
- Identify risks and mitigation (hot keys, storage growth, offline queue).

## Output checklist
- Produce a single architecture doc with: scope, NFR, domain model, module boundaries, data flow diagrams, API list, milestone plan.
- Include explicit assumptions and testable SLOs.


## References
Use these when deeper details are needed.
- `references/nfr-checklist.md`: Non-functional requirements checklist
- `references/module-boundaries.md`: Service/module boundaries and ownership
- `references/api-contracts.md`: Draft REST and WS contracts
- `references/data-flow.md`: Key data flow steps
- `references/milestone-plan.md`: Delivery milestone template
- `references/assumptions-template.md`: Assumptions template for scale
