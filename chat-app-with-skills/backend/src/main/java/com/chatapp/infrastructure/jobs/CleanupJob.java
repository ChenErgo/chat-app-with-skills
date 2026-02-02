package com.chatapp.infrastructure.jobs;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.chatapp.domain.entity.FeedInbox;
import com.chatapp.domain.entity.MessageReceipt;
import com.chatapp.domain.entity.UserSession;
import com.chatapp.infrastructure.mapper.FeedInboxMapper;
import com.chatapp.infrastructure.mapper.MessageReceiptMapper;
import com.chatapp.infrastructure.mapper.UserSessionMapper;
import java.time.LocalDateTime;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
public class CleanupJob {
  private static final Logger log = LoggerFactory.getLogger(CleanupJob.class);

  private final UserSessionMapper userSessionMapper;
  private final MessageReceiptMapper messageReceiptMapper;
  private final FeedInboxMapper feedInboxMapper;

  @Value("${app.cleanup.enabled:true}")
  private boolean enabled;

  @Value("${app.cleanup.session-revoked-days:7}")
  private long sessionRevokedDays;

  @Value("${app.cleanup.session-expired-days:7}")
  private long sessionExpiredDays;

  @Value("${app.cleanup.receipt-retention-days:30}")
  private long receiptRetentionDays;

  @Value("${app.cleanup.feed-inbox-retention-days:30}")
  private long feedInboxRetentionDays;

  public CleanupJob(
      UserSessionMapper userSessionMapper,
      MessageReceiptMapper messageReceiptMapper,
      FeedInboxMapper feedInboxMapper) {
    this.userSessionMapper = userSessionMapper;
    this.messageReceiptMapper = messageReceiptMapper;
    this.feedInboxMapper = feedInboxMapper;
  }

  @Scheduled(cron = "${app.cleanup.cron:0 30 3 * * ?}")
  public void run() {
    if (!enabled) return;
    LocalDateTime now = LocalDateTime.now();
    int revokedDeleted = 0;
    int expiredDeleted = 0;
    int receiptDeleted = 0;
    int inboxDeleted = 0;

    if (sessionRevokedDays > 0) {
      LocalDateTime cutoff = now.minusDays(sessionRevokedDays);
      revokedDeleted = userSessionMapper.delete(
          new LambdaQueryWrapper<UserSession>()
              .isNotNull(UserSession::getRevokedAt)
              .lt(UserSession::getRevokedAt, cutoff));
    }
    if (sessionExpiredDays > 0) {
      LocalDateTime cutoff = now.minusDays(sessionExpiredDays);
      expiredDeleted = userSessionMapper.delete(
          new LambdaQueryWrapper<UserSession>()
              .lt(UserSession::getExpiresAt, cutoff));
    }
    if (receiptRetentionDays > 0) {
      LocalDateTime cutoff = now.minusDays(receiptRetentionDays);
      receiptDeleted = messageReceiptMapper.delete(
          new LambdaQueryWrapper<MessageReceipt>()
              .lt(MessageReceipt::getDeliveredAt, cutoff)
              .and(w -> w.isNull(MessageReceipt::getReadAt)
                  .or()
                  .lt(MessageReceipt::getReadAt, cutoff)));
    }
    if (feedInboxRetentionDays > 0) {
      LocalDateTime cutoff = now.minusDays(feedInboxRetentionDays);
      inboxDeleted = feedInboxMapper.delete(
          new LambdaQueryWrapper<FeedInbox>()
              .lt(FeedInbox::getCreatedAt, cutoff));
    }

    log.info(
        "cleanup completed: sessions_revoked={}, sessions_expired={}, receipts={}, feed_inbox={}",
        revokedDeleted,
        expiredDeleted,
        receiptDeleted,
        inboxDeleted);
  }
}
