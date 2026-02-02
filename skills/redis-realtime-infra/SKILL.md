---
name: redis-realtime-infra
description: Redis design for presence, session cache, message sequences, fanout queues, and rate limiting. Use when defining Redis key patterns, TTLs, data structures, or cache/queue policies for realtime chat.
---

# Redis Realtime Infrastructure

## Overview
Define Redis keyspaces and data structures to support realtime chat performance.

## Keyspaces
- `session:{userId}` -> active device ids (set)
- `device:{deviceId}` -> session metadata (hash, TTL)
- `presence:{userId}` -> online status with last_seen (string)
- `otp:{account}` -> OTP code with short TTL
- `rate:{scope}:{id}` -> counter with TTL
- `msgseq:{conversationId}` -> atomic INCR for message seq
- `timeline:{userId}` -> list or zset for feed inbox (max length)

## Policies
- Use TTL for session and OTP keys.
- Use hash for device metadata; update on heartbeat.
- Use zset for feed timeline with score = post_id or timestamp.
- Cap zset/list length to avoid unbounded memory.
- Avoid hot keys by sharding with hash tags if needed.

## Operational guidance
- Define Redis persistence (AOF) for critical keys if needed.
- Monitor keyspace memory and eviction policy.
- Avoid large payloads in Redis; store references only.

## Output checklist
- Documented key patterns, TTLs, and max sizes.
- Mapping of each key to an access pattern.


## References
Use these when deeper details are needed.
- `references/keyspace.md`: Keyspace definitions
- `references/ttl-policy.md`: TTL policies
- `references/rate-limit-algorithms.md`: Rate limit approaches
- `references/presence.md`: Presence/heartbeat rules
