---
name: mysql-schema-chat
description: MySQL schema design for chat app entities (users, devices, sessions, conversations, messages, groups, feed) with indexes and retention rules. Use when creating or reviewing database tables, indexes, and data modeling decisions.
---

# MySQL Schema for Chat

## Overview
Design production MySQL tables and indexes for chat, group chat, and feed features.

## Conventions
- Use `utf8mb4`, `InnoDB`, and `BIGINT` primary keys.
- Use `created_at`, `updated_at`, `deleted` for soft delete where needed.
- Prefer composite indexes for access patterns.

## Core tables
- `users`: account, phone/email, password_hash, status.
- `user_profile`: nickname, avatar, bio, gender, birthday.
- `user_device`: user_id, device_id, platform, push_token, last_seen.
- `friend_relation`: user_id, friend_id, status, remark.
- `conversation`: id, type (single/group), last_message_id, last_message_at.
- `conversation_member`: conversation_id, user_id, role, join_at, mute.
- `message`: id, conversation_id, sender_id, type, content, seq, status, recall_at.
- `message_receipt`: message_id, user_id, delivered_at, read_at.
- `group`: group_id, name, owner_id, avatar, notice.
- `group_member`: group_id, user_id, role, join_at, mute.
- `feed_post`: post_id, user_id, content, visibility, created_at.
- `feed_media`: post_id, media_id, type, url, width, height.
- `feed_comment`: comment_id, post_id, user_id, content, reply_to.
- `feed_like`: post_id, user_id, created_at.
- `media`: media_id, owner_id, original_path, thumb_path, width, height, size.

## Index guidelines
- `message`: (conversation_id, seq), (sender_id, created_at)
- `conversation_member`: (user_id, updated_at), (conversation_id)
- `friend_relation`: (user_id, friend_id) unique
- `feed_post`: (user_id, post_id desc), (visibility, post_id desc)
- `feed_inbox` if used: (user_id, post_id desc)

## Output checklist
- DDL with explicit indexes and constraints.
- Documented access patterns for each table.
- Retention and archiving plan for messages and media.


## References
Use these when deeper details are needed.
- `references/schema.sql`: DDL starter schema
- `references/access-patterns.md`: Query access patterns
- `references/retention.md`: Retention and archive policy
