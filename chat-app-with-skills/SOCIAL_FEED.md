# Social Feed (Fanout on Write) (v1)

## 1. Data Model
- feed_post: post content + visibility
- feed_media: post_id -> media_id
- feed_comment: comment tree (reply_to_comment_id)
- feed_like: unique like per user per post
- feed_inbox: per-user timeline entries

## 2. Write Path (Publish)
1) Persist post + media
2) Enqueue fanout job
3) Fanout inserts post_id into feed_inbox for each follower
4) Cap inbox length (e.g., 1000 items)

## 3. Read Path (Timeline)
- Query feed_inbox by user_id with cursor pagination
- Batch load posts by post_id
- Attach media and comment/like counts
- Clients render media via `/media/file/{id}/thumb`

## 4. Visibility
- Public: friends only
- Private: self only
- Custom: include list

## 5. Worker Rules
- Batch followers
- Retry on failure with dead-letter queue
- Idempotent insert via unique constraint

## 6. API
### POST /feed/posts
```
{ "content": "...", "media_ids": [1001], "visibility": 0 }
```
### DELETE /feed/posts/{id}
Delete own post (soft delete).

### GET /feed/timeline?cursor=...&limit=20
```
{ "items": [ ... ], "next_cursor": "..." }
```

### POST /feed/posts/{id}/comments
```
{ "content": "...", "reply_to_comment_id": 9001 }
```

### POST /feed/posts/{id}/likes
### DELETE /feed/posts/{id}/likes
