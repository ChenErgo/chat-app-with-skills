# Failure Handling

- If variant generation fails, keep original and mark status.
- Retry processing via background job.
- Clean up orphaned files on deletion.
