# Flutter Chat UI (v1)

## 1. Screens
- Conversation list
- Chat detail
- Group members/settings
- Profile center

## 2. Chat List UI
- Use ListView.builder with reverse
- Message bubbles by type (text/image/system)
- Show status: sending/sent/delivered/read/failed
- Long-press actions: copy text, recall (own messages), resend failed
- Swipe to delete local message (client-only)
- Show WS connection banner when disconnected
- Conversation list shows unread badge + last message preview
- Chat bubbles show time (HH:mm)
- Message bubbles show avatar and nickname

## 3. Input Bar
- Text input + send
- Emoji toggle
- Attachment picker (image)
- Image flow: upload to `/media/upload`, then send type=2 with media_id
- Ensure iOS/Android gallery permissions for image_picker

## 4. Performance
- Paginate by seq
- Cache thumbnails
- Avoid rebuilds for unchanged items

## 5. Output Checklist
- Smooth scroll at 1k+ messages
- Read receipts and recall states visible
