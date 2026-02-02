# Access Patterns

- Load conversation list by user_id from conversation_member -> conversation.
- Load messages by conversation_id ordered by seq with limit.
- Load unread count by comparing last_read_seq to latest seq.
- Load feed timeline by user_id from feed_inbox.
