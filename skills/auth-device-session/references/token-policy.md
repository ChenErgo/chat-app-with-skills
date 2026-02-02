# Token Policy

- Access token TTL: 15-30 minutes.
- Refresh token TTL: 7-30 days.
- Refresh token bound to device_id and user agent hash.
- Rotate refresh token on each use.
- Revoke tokens on device logout.
