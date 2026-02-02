# Retry Policy

- Retry deliver with exponential backoff (1s, 2s, 4s, 8s, 16s).
- Stop after max attempts or TTL (e.g., 24h).
- Idempotent send by (sender_id, client_msg_id).
