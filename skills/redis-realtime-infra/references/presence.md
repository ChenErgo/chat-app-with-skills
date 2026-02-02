# Presence

- Client sends heartbeat every 30-60s.
- Server updates presence:{userId} and device last_seen.
- Mark offline after 2 missed heartbeats.
