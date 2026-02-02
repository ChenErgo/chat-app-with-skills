# Realtime Messaging (v1)

## 1. WebSocket Frame
```
{
  "type": "msg_send",
  "req_id": "uuid",
  "ts": 1700000000,
  "payload": {}
}
```
- Client should send ping every ~20s; server replies pong.

## 2. Events
- auth
- ping
- msg_send
- msg_ack
- msg_deliver
- msg_read
- msg_recall
- msg_delivered
- error

## 2.1 Message Types
- type=1: text (content = text)
- type=2: image (content = media_id as string)

## 3. Message Lifecycle
1) Client sends msg_send with client_msg_id
2) Server validates and persists message
3) Server assigns msg_id and seq
4) Server replies msg_ack to sender
5) Server delivers to recipients
6) Recipients send msg_read

## 4. Reliability
- Per-conversation ordering via seq
- Idempotency: (sender_id, client_msg_id) unique
- Retry delivery with exponential backoff: 1s, 2s, 4s, 8s, 16s
- Stop after TTL (24h) or max attempts

## 4.1 Client Retry
- Client retries msg_send if no msg_ack within 5s
- Max 3 retries; safe due to (sender_id, client_msg_id) idempotency
- WebSocket reconnect backoff: 1,2,4,8,16,32s

## 5. Offline Handling
- Store undelivered messages per user in MySQL
- On reconnect, sync by last_ack_seq
- Cleanup after read or after retention TTL (30 days)

## 5.1 Sync API
- POST /conversations/{id}/sync with last_seq to pull missed messages

## 5.2 Push (offline)
- When recipient offline, send push with conversation_id and message_id

## 6. Read Receipt
- Client sends msg_read with last_seq
- Server updates conversation_member.last_read_seq
- Server notifies sender

## 7. Recall Rules
- Recall allowed within 5 minutes
- Mark message status = RECALLED and set recall_at
- Notify all recipients with msg_recall
- Keep audit record for moderation
- Recall API: POST /conversations/{id}/recall triggers msg_recall broadcast

## 8. Example Payloads
### msg_send
```
{ "conversation_id": 1, "client_msg_id": "uuid", "type": 1, "content": "hello" }
```
Image:
```
{ "conversation_id": 1, "client_msg_id": "uuid", "type": 2, "content": "1001" }
```

### msg_ack
```
{ "client_msg_id": "uuid", "msg_id": 1001, "seq": 123, "created_at": "2025-01-01T10:00:00", "ts": 1700000001 }
```

### msg_deliver
```
{ "conversation_id": 1, "msg_id": 1001, "seq": 123, "sender_id": 2001, "type": 1, "content": "hello", "created_at": "2025-01-01T10:00:00" }
```

### msg_read
```
{ "conversation_id": 1, "user_id": 2001, "last_seq": 123 }
```

### msg_delivered
```
{ "conversation_id": 1, "message_id": 1001, "user_id": 2002 }
```

### msg_recall
```
{ "conversation_id": 1, "msg_id": 1001, "recall_at": 1700000002 }
```
