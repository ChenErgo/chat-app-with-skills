---
name: auth-device-session
description: Authentication, verification code login, password login, and device/session management for the chat app. Use when implementing phone/email login, OTP flows, token issuance, multi-device concurrency, session revocation, or device trust.
---

# Auth, Device, Session

## Overview
Implement production-grade auth with password and OTP, plus device-aware multi-session control.

## Workflow
### 1) Define auth flows
- Support register and login via phone/email + password.
- Support OTP login for phone/email.
- Support password reset via OTP.

### 2) Define token strategy
- Issue access token (short TTL) and refresh token (long TTL).
- Bind refresh token to device id and user agent hash.
- Store token metadata for revocation.

### 3) Define device model
- Register device on first login with device id, platform, push token.
- Track active sessions per user with last_seen and ip.
- Implement device list and force logout.

### 4) Implement rate limits and security
- Limit OTP sends per account and per IP.
- Hash passwords with bcrypt or argon2.
- Add login risk checks: new device, too many failures.
- Enforce MFA-ready structure even if disabled.

### 5) Define APIs
- POST /auth/register
- POST /auth/login/password
- POST /auth/login/otp/send
- POST /auth/login/otp/verify
- POST /auth/token/refresh
- POST /auth/logout
- GET /devices
- POST /devices/revoke

## Output checklist
- Endpoints implemented with validation and error codes.
- Device list shows active sessions across devices.
- Tokens can be revoked per device or globally.


## References
Use these when deeper details are needed.
- `references/auth-flows.md`: Auth flow steps
- `references/token-policy.md`: Token TTL and rotation
- `references/rate-limit.md`: Rate limit baseline
- `references/device-model.md`: Device/session fields and rules
- `references/api-examples.md`: Request/response example
