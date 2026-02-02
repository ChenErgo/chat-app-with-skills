-- Core schema (simplified)
CREATE TABLE users (
  id BIGINT PRIMARY KEY,
  account VARCHAR(128) NOT NULL,
  phone VARCHAR(32),
  email VARCHAR(128),
  password_hash VARCHAR(255),
  status TINYINT NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL,
  UNIQUE KEY uk_account (account)
);

CREATE TABLE user_device (
  id BIGINT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  device_id VARCHAR(128) NOT NULL,
  platform VARCHAR(16) NOT NULL,
  push_token VARCHAR(256),
  last_seen DATETIME,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL,
  UNIQUE KEY uk_user_device (user_id, device_id)
);

CREATE TABLE conversation (
  id BIGINT PRIMARY KEY,
  type TINYINT NOT NULL,
  last_message_id BIGINT,
  last_message_at DATETIME,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL
);

CREATE TABLE conversation_member (
  id BIGINT PRIMARY KEY,
  conversation_id BIGINT NOT NULL,
  user_id BIGINT NOT NULL,
  role TINYINT NOT NULL DEFAULT 0,
  join_at DATETIME NOT NULL,
  UNIQUE KEY uk_conv_user (conversation_id, user_id),
  KEY idx_user (user_id)
);

CREATE TABLE message (
  id BIGINT PRIMARY KEY,
  conversation_id BIGINT NOT NULL,
  sender_id BIGINT NOT NULL,
  type TINYINT NOT NULL,
  content TEXT,
  seq BIGINT NOT NULL,
  status TINYINT NOT NULL DEFAULT 0,
  recall_at DATETIME,
  created_at DATETIME NOT NULL,
  KEY idx_conv_seq (conversation_id, seq),
  KEY idx_sender_time (sender_id, created_at)
);

CREATE TABLE message_receipt (
  id BIGINT PRIMARY KEY,
  message_id BIGINT NOT NULL,
  user_id BIGINT NOT NULL,
  delivered_at DATETIME,
  read_at DATETIME,
  UNIQUE KEY uk_msg_user (message_id, user_id)
);

CREATE TABLE feed_post (
  id BIGINT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  content TEXT,
  visibility TINYINT NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL,
  KEY idx_user_post (user_id, id)
);

CREATE TABLE feed_inbox (
  id BIGINT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  post_id BIGINT NOT NULL,
  created_at DATETIME NOT NULL,
  KEY idx_user_post (user_id, post_id)
);
