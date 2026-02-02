package com.chatapp.application.notification;

import java.util.List;
import java.util.Map;

public interface PushService {
  void pushToUsers(List<Long> userIds, String title, String body, Map<String, String> data);
}
