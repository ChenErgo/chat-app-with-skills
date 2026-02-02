# Redis Keyspace

- session:{userId} -> set of device_id
- device:{deviceId} -> hash (user_id, platform, last_seen)
- presence:{userId} -> string (online/offline + ts)
- otp:{account} -> string (code)
- rate:{scope}:{id} -> counter
- msgseq:{conversationId} -> string (INCR)
- timeline:{userId} -> zset (post_id)
