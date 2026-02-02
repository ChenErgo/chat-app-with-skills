# Rate Limit Algorithms

- Use token bucket or sliding window per account and per IP.
- Use Redis Lua for atomic check+incr.
- Return retry_after seconds to client.
