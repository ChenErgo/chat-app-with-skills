---
name: social-feed
description: Friend circle (feed) design with fanout-on-write, posts, comments, likes, and timeline queries. Use when implementing feed storage, fanout jobs, or feed APIs.
---

# Social Feed (Fanout on Write)

## Overview
Implement a feed timeline using write fanout to per-user inbox.

## Workflow
### 1) Post creation
- Persist post and media metadata in MySQL.
- Enqueue fanout job to all followers.

### 2) Fanout job
- For each follower, insert post_id into `feed_inbox` (MySQL or Redis).
- Enforce max inbox length and drop old items.

### 3) Timeline query
- Read `feed_inbox` by user_id with cursor paging.
- Fetch post details in batch to render timeline.

### 4) Interactions
- Support comment and like with optimistic counts.
- Prevent duplicate likes with unique constraint.

## Output checklist
- Fanout worker design and retry strategy.
- Timeline pagination format (since_id or cursor).
- Visibility rules (self, friends, privacy settings).


## References
Use these when deeper details are needed.
- `references/fanout-worker.md`: Fanout worker logic
- `references/inbox-schema.md`: Inbox table schema
- `references/timeline-api.md`: Timeline API contract
- `references/privacy-visibility.md`: Visibility rules
