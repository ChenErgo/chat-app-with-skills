# Ops & Capacity Guide (v1)

## 1. Target Defaults (editable)
- DAU: 100k
- Peak online WS connections: 15k
- Peak message QPS: 5k
- Daily media uploads: 200 GB
- Max group size: 500
- Offline retention: 30 days
- Recall window: 5 minutes
- P95 message latency: 300 ms

## 2. Scaling Notes
### MySQL
- Add indexes: message(conv_id, seq), friend_relation(user_id), feed_inbox(user_id, post_id)
- Split read/write when QPS > 5k
- Use binlog + backups for recovery

### Redis
- Keys: msgseq:{conversationId}, otp:{account}, login:fail:{account}
- Keep maxmemory with eviction policy (allkeys-lru)
- Separate cache vs. rate-limit if needed

### WS Layer
- Keep connection per device, ping every 20s
- Use sticky sessions or shared session registry (redis) in multi-node

## 3. Storage
- Media on local disk for dev; use object storage for prod
- Async image processing for large files

## 4. Alerts (baseline)
- WS connection drops > 5% in 5 min
- Login failure rate > 5% in 10 min
- Redis memory > 80%
- DB slow queries > 1s count > 100/min

## 5. Load Test Checklist
- 10k WS connections
- 2k msg/s sustained for 10 min
- 5k media uploads/hour
