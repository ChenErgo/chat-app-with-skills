# Chat App Architecture (v1)

## 1. Scope and Features
- 1:1 chat and group chat
- Multi-device online, device/session management
- Message delivery guarantees: ACK, retry, offline messages, read receipts, recall
- Friend circle feed (fanout on write)
- Media upload (local disk) with original + compressed + cropped variants
- User profile center and basic relationships
- Push notifications for offline delivery

## 2. Tech Stack
- Backend: Java 17, Spring Boot 3, MyBatis Plus, Redis, MySQL
- Client: Flutter (iOS + Android)
- Storage: Local disk for media; MySQL for metadata; Redis for realtime state

## 3. Assumptions (default values)
- DAU: 100,000
- Peak concurrent WS: 30,000
- Msg QPS (peak): 2,000
- Media uploads per day: 50,000
- Max group size: 500
- Offline retention days: 30
- Recall window minutes: 5
- Target latency p95 (send/read): 300ms / 800ms
- Data retention policy: messages 90 days online, archive beyond; media retained until user deletion

## 4. Non-Functional Requirements and SLOs
### Availability and Reliability
- Target availability: 99.9%
- Message delivery SLA: 95% within 1s, 99% within 5s
- Offline retention: 30 days

### Performance
- p95 send latency (online recipient): 300ms
- p95 timeline read latency: 800ms
- Peak WebSocket connections: 30,000
- Peak message QPS and fanout QPS: 2,000 / 20,000 (fanout worst case)

### Durability and Consistency
- Persist message before ACK
- Per-conversation ordering by seq
- Read receipts eventually consistent within bounded delay
- Feed timeline is eventually consistent

### Security
- Password hash: bcrypt/argon2
- OTP rate limits per account and IP
- Token revocation per device or global

### Observability
- Metrics: WS connections, msg QPS, delivery lag, error rates
- Logs: auth, send, deliver, recall, media processing
- Tracing: request_id across REST and WS

## 5. Domain Model (Core Entities)
- User, UserProfile
- Device, Session
- FriendRelation
- Conversation, ConversationMember
- Message, MessageReceipt
- Group, GroupMember
- FeedPost, FeedComment, FeedLike, FeedInbox
- Media

## 6. ID and Sequence Strategy
- IDs: snowflake-style 64-bit IDs (unique across services)
- Message ordering: per-conversation `seq` generated atomically (Redis INCR + DB persist)
- Client idempotency: `client_msg_id` per sender

## 7. Module Boundaries (Modular Monolith)
- Auth: login, OTP, tokens, session registry
- User: profile, settings, privacy
- Relationship: friends, blocks
- Messaging: conversations, messages, receipts, recall, WS routing
- Group: lifecycle, roles, membership
- Feed: posts, comments, likes, fanout workflow
- Media: upload, storage layout, processing
- Notification: push sending and preferences
- Admin: moderation, audit, abuse

## 8. Key Data Flows
### 8.1 Message Send
1) Client sends `msg_send` with client_msg_id
2) Server validates, persists, assigns msg_id + seq
3) Server enqueues delivery tasks
4) Server replies `msg_ack` to sender
5) Server delivers to online recipients; stores offline for others

### 8.2 Read Receipt
1) Client sends `msg_read` with last_seq
2) Server records read position
3) Server notifies sender with `msg_read`

### 8.3 Recall
1) Client sends `msg_recall`
2) Server checks recall window and permissions
3) Server marks message recalled and notifies recipients

### 8.4 Feed Publish (Fanout on Write)
1) Persist post and media
2) Fanout job inserts post_id to follower inbox
3) Timeline reads inbox then hydrates posts

### 8.5 Media Upload
1) Upload to server (multipart)
2) Save original to local disk
3) Generate compressed and cropped variants
4) Persist metadata and URLs

## 9. API Contracts (Draft)
### REST
- POST /auth/register
- POST /auth/login/password
- POST /auth/login/otp/send
- POST /auth/login/otp/verify
- POST /auth/token/refresh
- POST /auth/logout
- GET /devices
- POST /devices/revoke

- GET /users/me
- PATCH /users/me
- GET /users/{id}

- POST /friends/request
- POST /friends/accept
- POST /friends/block
- GET /friends

- GET /conversations
- POST /conversations
- GET /conversations/{id}/messages?cursor=...

- POST /groups
- PATCH /groups/{id}
- POST /groups/{id}/members
- DELETE /groups/{id}/members/{userId}

- POST /feed/posts
- GET /feed/timeline?cursor=...
- POST /feed/posts/{id}/comments
- POST /feed/posts/{id}/likes

- POST /media/upload
- GET /media/{id}

### WebSocket Events
- auth
- ping
- msg_send
- msg_ack
- msg_deliver
- msg_read
- msg_recall
- error

### Error Format
- code: STRING (MODULE_XXX)
- message: STRING
- request_id: STRING

## 10. Background Jobs
- Message delivery retry worker
- Offline message cleanup worker
- Feed fanout worker
- Media processing worker
- Push notification worker

## 11. Risks and Mitigations
- Hot keys for large groups -> shard by conversationId hash
- Fanout write amplification -> batch inserts and cap inbox size
- Media disk growth -> retention policy and periodic cleanup
- Offline message backlog -> TTL and paging sync

## 12. Delivery Milestones
- M1: Foundation (boot + MySQL/Redis + auth)
- M2: Messaging Core (conversation, message, WS, ack/read/recall)
- M3: Groups and Media (group membership, media pipeline)
- M4: Feed (post/comment/like + fanout)
- M5: Client MVP (Flutter base + chat UI)
- M6: Push and Polish (push, device mgmt, stability)
