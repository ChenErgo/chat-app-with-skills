# Fanout Worker

- Batch followers to avoid large transactions.
- Use retry with dead-letter on failure.
- Keep idempotent insert by unique constraint.
