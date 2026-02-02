# Push Notifications (v1)

## 1. Client Setup
- Request notification permission
- Get device token and upload to backend
- Refresh token on app reinstall or change
- Firebase config files required (google-services.json / GoogleService-Info.plist)

## 2. Backend Setup
- Store push token per device
- Send push only to offline devices
- Avoid duplicates across multiple devices
- Use Firebase Admin SDK if app.push.provider=fcm

## 3. Payload
### FCM data payload
```
{ "type": "chat", "conversation_id": "...", "message_id": "...", "group_id": "...", "title": "New message" }
```

### APNS
- Use content-available for silent updates when needed
- Support deep link to conversation

## 4. Token Lifecycle
- Update on login and on app start if changed
- Clear on logout

## 5. Output Checklist
- Token registration endpoint implemented
- Push service with retry and throttle
- FCM push service implemented (app.push.provider=fcm)
- FCM credentials path configured in app.push.fcm.credentials-path
