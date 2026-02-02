# Feed Inbox Schema

CREATE TABLE feed_inbox (
  id BIGINT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  post_id BIGINT NOT NULL,
  created_at DATETIME NOT NULL,
  UNIQUE KEY uk_user_post (user_id, post_id),
  KEY idx_user_post (user_id, post_id)
);
