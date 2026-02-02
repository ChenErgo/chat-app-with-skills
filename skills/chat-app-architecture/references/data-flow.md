# Data Flows

## Message send
1) Client sends msg_send with client_msg_id.
2) Server validates, persists, assigns msg_id + seq.
3) Server enqueues delivery tasks.
4) Server replies msg_ack to sender.
5) Server delivers to online recipients; stores offline for others.

## Read receipt
1) Client sends msg_read with last_seq.
2) Server records read position.
3) Server notifies sender with msg_read.

## Recall
1) Client sends msg_recall.
2) Server checks window and permissions.
3) Server marks message recalled and notifies recipients.

## Feed publish
1) Persist post and media.
2) Fanout job inserts post_id to follower inbox.
3) Timeline reads inbox then hydrates posts.
