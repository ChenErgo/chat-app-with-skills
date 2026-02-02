# Test Plan (v1)

## 1. Automated
- Backend unit: `mvn test` (see `scripts/run-tests.sh`)
- Flutter unit/widget: `flutter test`
- Static analysis: `flutter analyze`
- CI: `.github/workflows/ci.yml`

## 2. Manual Acceptance
### Auth & Device
- Register with OTP, login with password + deviceId
- Refresh token flow when access expires
- Multi-device login; revoke device removes session; revoked device cannot refresh

### Chat & Group
- Send text/image messages (ACK, retry)
- Delivered/read receipts update on other device
- Recall within 5 minutes; recall after 5 minutes fails
- Offline delivery: user offline receives push; message sync after reconnect
- Deep link to message: open via push payload and highlight message

### Feed
- Create post with images; verify write-fanout feed
- Like/unlike; comment; delete own post

### Media
- Upload image stores original + crop/thumbnail
- Avatar update keeps old media and uses crop URL

### Settings
- Toggle push notifications, verify foreground snackbar

## 3. Non-functional
- WS reconnect after network drop
- Heartbeat ping keeps WS alive
- Large group (max_members) still delivers messages

## 4. Load/Capacity (smoke)
- Use simple scripts or Postman to push 50-100 msg/sec to validate p95 latency target
