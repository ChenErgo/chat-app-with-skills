# API Contracts (v1)

## Conventions
- All responses wrap data with standard envelope.
- Timestamps are ISO-8601 strings or epoch ms (choose one and stay consistent).
- Pagination uses `cursor` + `limit`.

### Response envelope
```
{
  "code": "OK",
  "message": "",
  "request_id": "...",
  "data": {}
}
```

### Error format
```
{
  "code": "AUTH_001",
  "message": "Invalid credentials",
  "request_id": "..."
}
```

## Auth
### POST /auth/register
Request:
```
{ "account": "user@example.com", "password": "***", "otp_code": "123456", "device_id": "ios-uuid", "platform": "ios" }
```
Response:
```
{ "access_token": "...", "refresh_token": "...", "expires_in": 1800 }
```

### POST /auth/login/password
Request:
```
{ "account": "user@example.com", "password": "***", "device_id": "ios-uuid", "platform": "ios" }
```
Response:
```
{ "access_token": "...", "refresh_token": "...", "expires_in": 1800 }
```

### POST /auth/login/otp/send
Request:
```
{ "account": "user@example.com", "type": "email" }
```

### POST /auth/login/otp/verify
Request:
```
{ "account": "user@example.com", "otp_code": "123456", "device_id": "ios-uuid", "platform": "ios" }
```

### POST /auth/token/refresh
Request:
```
{ "refresh_token": "...", "device_id": "ios-uuid" }
```

### POST /auth/logout
Request:
```
{ "device_id": "ios-uuid" }
```

### GET /devices
Response:
```
[ { "device_id": "ios-uuid", "platform": "ios", "last_seen": "..." } ]
```

### POST /devices/revoke
Request:
```
{ "device_id": "ios-uuid" }
```

## Users
### GET /users/me
### PATCH /users/me
Request:
```
{ "nickname": "A", "avatar_media_id": 1001, "bio": "..." }
```

### GET /users/{id}

## Friends
### POST /friends/request
Request:
```
{ "to_user_id": 2001 }
```

### POST /friends/accept
Request:
```
{ "request_id": 9001 }
```

### POST /friends/block
Request:
```
{ "user_id": 2001 }
```

### GET /friends
Response:
```
[ { "user_id": 2001, "remark": "..." } ]
```

### GET /friends/requests?status=0
Response:
```
[ { "id": 10, "from_user_id": 2001, "to_user_id": 1001, "status": 0, "created_at": "..." } ]
```

## Conversations and Messages
### GET /conversations
Response:
```
[ { "id": 1, "type": 1, "last_message_id": 10, "last_message_text": "hi", "unread": 2 } ]
```
For group conversations, include group_id.

### POST /conversations
Request:
```
{ "type": 1, "member_ids": [2001] }
```

### GET /conversations/{id}/messages?cursor=...&limit=20
Response:
```
{ "items": [ ... ], "next_cursor": "..." }
```
Item fields include: id, sender_id, type, content, seq, status, recall_at, created_at.
Message type:
- type=1 (text): content is plain text
- type=2 (image): content is media_id string; client fetches `/media/{id}` for URLs

### POST /conversations/{id}/sync
Request:
```
{ "last_seq": 120 }
```
Response:
```
{ "conversation_id": 1, "items": [ ... ], "next_seq": 130 }
```

### POST /conversations/{id}/read
Request:
```
{ "last_seq": 123 }
```

### POST /conversations/{id}/delivered
Request:
```
{ "message_id": 1001 }
```

### POST /conversations/{id}/recall
Request:
```
{ "message_id": 1001 }
```

## Groups
### POST /groups
Request:
```
{ "name": "Team", "avatar_media_id": 1001 }
```

### GET /groups/{id}
Response:
```
{ "id": 1, "owner_id": 1001, "name": "Team", "avatar_media_id": 1001, "notice": "...", "max_members": 500 }
```

### PATCH /groups/{id}
Request:
```
{ "name": "New name", "notice": "..." }
```

### POST /groups/{id}/members
Request:
```
{ "user_ids": [2001, 2002] }
```

### DELETE /groups/{id}/members/{userId}

### GET /groups/{id}/members
Response:
```
[ { "user_id": 2001, "role": 0, "join_at": "..." } ]
```

## Feed
### POST /feed/posts
Request:
```
{ "content": "...", "media_ids": [1001], "visibility": 0 }
```

### GET /feed/timeline?cursor=...&limit=20
Response:
```
{ "items": [ ... ], "next_cursor": "..." }
```
Each item includes: post_id, user_id, content, created_at, media_ids, liked, like_count, comment_count.

### POST /feed/posts/{id}/comments
Request:
```
{ "content": "...", "reply_to_comment_id": 9001 }
```

### GET /feed/posts/{id}/comments
Response:
```
[ { "id": 1, "user_id": 1001, "content": "...", "reply_to_comment_id": null, "created_at": "..." } ]
```

### POST /feed/posts/{id}/likes
### DELETE /feed/posts/{id}/likes
### DELETE /feed/posts/{id}

### GET /feed/posts/{id}/likes
Response:
```
[ { "user_id": 1001, "created_at": "..." } ]
```
### DELETE /feed/posts/{id}

## Media
### POST /media/upload (multipart)
Response:
```
{ "media_id": 1001, "original_url": "...", "thumb_url": "...", "crop_url": "..." }
```

### GET /media/file/{id}/{variant}
variant = orig | thumb | crop

### GET /media/{id}
Response:
```
{ "media_id": 1001, "mime_type": "image/jpeg", "original_url": "..." }
```

## Device Push Token
### POST /devices/push-token
Request:
```
{ "device_id": "ios-uuid", "platform": "ios", "push_token": "..." }
```

## WebSocket Protocol
### Frame
```
{ "type": "msg_send", "req_id": "uuid", "ts": 1700000000, "payload": {} }
```

### msg_send
Payload:
```
{ "conversation_id": 1, "client_msg_id": "uuid", "type": 1, "content": "hello" }
```

### msg_ack
Payload:
```
{ "client_msg_id": "uuid", "msg_id": 1001, "seq": 123, "ts": 1700000001 }
```

### msg_deliver
Payload:
```
{ "conversation_id": 1, "msg_id": 1001, "seq": 123, "sender_id": 2001, "type": 1, "content": "hello" }
```

### msg_read
Payload:
```
{ "conversation_id": 1, "user_id": 2001, "last_seq": 123 }
```

### msg_delivered
Payload:
```
{ "conversation_id": 1, "message_id": 1001, "user_id": 2002 }
```

### msg_recall
Payload:
```
{ "conversation_id": 1, "msg_id": 1001, "recall_at": 1700000002 }
```

### error
Payload:
```
{ "code": "MSG_001", "message": "Conversation not found" }
```
