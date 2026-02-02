# API Contracts (Draft)

## REST endpoints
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
- POST /conversations (create single/group)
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

## WebSocket events
- auth
- ping
- msg_send
- msg_ack
- msg_deliver
- msg_read
- msg_recall
- error

## Error format
- code: STRING (MODULE_XXX)
- message: STRING
- request_id: STRING
