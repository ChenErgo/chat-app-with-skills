# Auth, Device, Session (v1)

## 1. Auth Flows
### Register
1) Validate phone/email
2) Verify OTP
3) Create user + profile
4) Issue tokens and register device

### Password Login
1) Verify password hash
2) Register/update device session
3) Issue access + refresh tokens

### OTP Login
1) Send OTP (rate limited)
2) Verify OTP
3) Register/update device session
4) Issue tokens

### Password Reset
1) Send OTP
2) Verify OTP
3) Update password hash

## 2. Token Policy
- Access token TTL: 20 minutes
- Refresh token TTL: 30 days
- Refresh token bound to device_id + user_agent_hash
- Rotate refresh token on each use
- Revoke on device logout or account reset

## 3. Device Model
Fields:
- device_id (client generated)
- platform (ios/android)
- push_token
- last_seen
- ip_address
- user_agent_hash

Rules:
- Allow multiple devices per user
- Support revoke per device or all devices
- Update last_seen on heartbeat

## 4. Rate Limits
- OTP send: 1/min, 5/hour per account
- OTP verify: 5/10min per account
- Login attempts: 5/10min per account + IP
- Registration: 3/hour per IP

## 5. Security Notes
- Password hash: bcrypt or argon2
- Store refresh_token hash only
- Detect suspicious login from new device/IP

## 6. API Summary
- POST /auth/register
- POST /auth/login/password
- POST /auth/login/otp/send
- POST /auth/login/otp/verify
- POST /auth/token/refresh
- POST /auth/logout
- GET /devices
- POST /devices/revoke
