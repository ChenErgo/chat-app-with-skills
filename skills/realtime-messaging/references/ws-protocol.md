# WebSocket Protocol

## Frame format
{
  "type": "msg_send",
  "req_id": "uuid",
  "ts": 1700000000,
  "payload": {}
}

## Events
- auth
- ping
- msg_send
- msg_ack
- msg_deliver
- msg_read
- msg_recall
- error
