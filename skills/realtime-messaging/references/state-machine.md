# Message State Machine

- NEW -> STORED -> DELIVERED -> READ
- Recall allowed from STORED/DELIVERED within window.
- Recall sets status to RECALLED and notifies recipients.
