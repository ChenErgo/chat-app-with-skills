# Logging and Tracing

## Required fields
- request_id
- user_id (if authenticated)
- device_id (if available)
- path and method

## Guidelines
- Log at INFO for business events.
- Log at WARN for user errors.
- Log at ERROR for system failures.
