# Offline Storage

- Store undelivered messages per user in MySQL.
- On device reconnect, sync by last_ack_seq.
- Cleanup after read or after retention TTL.
