# Device Model

## Fields
- device_id (client generated, persistent)
- platform (ios/android)
- push_token
- last_seen
- ip_address
- user_agent_hash

## Rules
- Allow multiple devices per user.
- Support revoke per device or all devices.
- Update last_seen on heartbeat or active use.
