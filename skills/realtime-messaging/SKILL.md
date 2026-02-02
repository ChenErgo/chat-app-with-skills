---
name: realtime-messaging
description: WebSocket protocol and message delivery reliability (ACK, retry, offline, read, recall) for the chat app. Use when designing or implementing realtime messaging flows and server-client events.
---

# Realtime Messaging

## Overview
Design the WebSocket protocol and reliability rules for chat messaging.

## Protocol
- Use JSON frames with `type`, `req_id`, `payload`, `ts`.
- Define events: `auth`, `ping`, `msg_send`, `msg_ack`, `msg_deliver`, `msg_read`, `msg_recall`, `error`.

## Message lifecycle
- Client sends `msg_send` with client_msg_id.
- Server persists message, assigns msg_id and seq.
- Server delivers to recipients and returns `msg_ack`.
- Recipients send `msg_read` for read receipts.

## Reliability
- Use per-conversation seq to order messages.
- Retry delivery with backoff until ack or TTL.
- Store offline messages for offline devices.
- Make send API idempotent by client_msg_id + sender_id.

## Recall rules
- Allow recall within configured time window.
- Mark message as recalled, keep audit record.
- Notify all recipients with `msg_recall`.

## Output checklist
- Event schema list and payload examples.
- State machine for message delivery.
- Retry strategy and offline retention policy.


## References
Use these when deeper details are needed.
- `references/ws-protocol.md`: WS frame format and events
- `references/state-machine.md`: Message state machine
- `references/retry-policy.md`: Retry/backoff rules
- `references/offline-storage.md`: Offline storage logic
