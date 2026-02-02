# NFR Checklist

## Availability and reliability
- Target availability (e.g., 99.9% or 99.95%).
- Message delivery SLA (e.g., 95% within 1s, 99% within 5s).
- Offline message retention window (e.g., 7-30 days).

## Performance
- p95 send latency for online recipients.
- p95 timeline read latency.
- Peak concurrent WebSocket connections.
- Peak message QPS and fanout QPS.

## Data durability
- Message persistence before ack.
- Media storage durability and backup policy.
- Audit logs for recall and moderation.

## Consistency
- Per-conversation ordering guarantees.
- Read receipt correctness and delay bounds.
- Eventual consistency bounds for feed.

## Security
- Password hashing policy.
- OTP and login rate limiting.
- Token revocation and device controls.

## Observability
- Required metrics: WS connections, msg QPS, error rates, lag.
- Required logs: auth, send, deliver, recall.
- Tracing: request id for API and WS events.

## Compliance
- Data retention policy.
- User data export and deletion flows.
