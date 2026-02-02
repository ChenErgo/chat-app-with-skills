---
name: push-notifications
description: Push notification integration for iOS/Android with device token registration and offline message push. Use when implementing FCM/APNS setup, device token storage, and backend push sending logic.
---

# Push Notifications

## Overview
Enable offline message push for iOS and Android.

## Workflow
### 1) Client setup
- Register for push permissions.
- Obtain device token and upload to backend.
- Refresh token on app reinstall or change.

### 2) Backend setup
- Store device push token per device.
- Send push on offline message or mention.
- Avoid duplicate pushes for multiple devices.

### 3) Payload design
- Use data payload with conversation_id and message_id.
- Support deep link navigation on tap.

## Output checklist
- Device token registration endpoint implemented.
- Push sending service with rate limits.
- Fallback behavior when push fails.


## References
Use these when deeper details are needed.
- `references/device-token.md`: Token lifecycle
- `references/payloads.md`: Payload examples
- `references/backend-sending.md`: Send rules
- `references/ios-android-setup.md`: Client setup
