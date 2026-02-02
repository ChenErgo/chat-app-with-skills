# API Examples

## POST /auth/login/password
Request:
{
  "account": "user@example.com",
  "password": "********",
  "device_id": "ios-uuid",
  "platform": "ios"
}

Response:
{
  "access_token": "...",
  "refresh_token": "...",
  "expires_in": 1800
}
