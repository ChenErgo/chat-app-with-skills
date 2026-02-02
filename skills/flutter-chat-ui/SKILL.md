---
name: flutter-chat-ui
description: Flutter chat UI components and performance patterns for 1:1 and group chat. Use when building chat screens, message lists, input bars, media previews, or read/receipt indicators.
---

# Flutter Chat UI

## Overview
Implement responsive chat UI with large message lists and rich input.

## Core screens
- Conversation list
- Chat detail
- Group members and settings
- Profile center

## UI guidelines
- Use `ListView.builder` with reverse scrolling.
- Render message bubbles with separate widgets by type.
- Show delivery state: sending, sent, delivered, read, failed.
- Support long-press actions (copy, recall, delete).
- Support image preview and gallery.

## Performance
- Paginate message history by seq.
- Cache image thumbnails with `cached_network_image`.
- Avoid heavy rebuilds; memoize message item widgets.

## Output checklist
- Chat list scroll is smooth at 1k+ messages.
- Input supports text, emoji, and image picker.
- Read receipts and recall states render correctly.


## References
Use these when deeper details are needed.
- `references/ui-spec.md`: UI spec
- `references/message-types.md`: Message type list
- `references/performance.md`: Performance notes
- `references/input-bar.md`: Input bar behavior
