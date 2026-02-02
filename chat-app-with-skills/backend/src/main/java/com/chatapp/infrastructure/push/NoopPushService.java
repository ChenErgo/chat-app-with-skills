package com.chatapp.infrastructure.push;

import com.chatapp.application.notification.PushService;
import java.util.List;
import java.util.Map;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;

@Service
@ConditionalOnProperty(prefix = "app.push", name = "provider", havingValue = "noop", matchIfMissing = true)
public class NoopPushService implements PushService {
  @Override
  public void pushToUsers(List<Long> userIds, String title, String body, Map<String, String> data) {
    // no-op fallback when push provider is not configured
  }
}
