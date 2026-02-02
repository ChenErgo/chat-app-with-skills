# Redis Realtime Infrastructure (v1)

## 1. Keyspace Design
- session:{userId} -> SET of device_id
- device:{deviceId} -> HASH (user_id, platform, last_seen, ip, ua_hash)
- presence:{userId} -> STRING (online|offline + last_seen_ts)
- otp:{account} -> STRING (otp code)
- rate:{scope}:{id} -> counter (sliding window or token bucket)
- msgseq:{conversationId} -> STRING (atomic INCR)
- timeline:{userId} -> ZSET (post_id) score=post_id or timestamp

## 2. TTL Policy
- otp:* -> 5 minutes
- rate:* -> 10-60 minutes
- presence:* -> 2x heartbeat interval
- device:* -> 7-30 days
- session:* -> 7-30 days

## 3. Access Patterns
- Login: update device:{deviceId}, add device to session:{userId}
- Heartbeat: update device:{deviceId}, presence:{userId}
- Send msg: INCR msgseq:{conversationId}
- Feed fanout: ZADD timeline:{userId} post_id

## 4. Rate Limiting
- OTP send and verify per account and per IP
- Login attempts per account and per IP
- Use Lua for atomic check+incr; return retry_after

## 5. Presence
- Client heartbeat every 30-60s
- Mark offline after 2 missed heartbeats

## 6. Operational Notes
- Avoid large payloads in Redis; store IDs only
- Monitor keyspace memory and eviction policy
- Consider AOF for session/sequence keys if needed

## 7. Output Checklist
- Key patterns and TTLs documented
- Mapping to usage flows documented
