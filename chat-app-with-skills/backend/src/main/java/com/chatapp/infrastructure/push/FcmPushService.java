package com.chatapp.infrastructure.push;

import com.chatapp.application.notification.PushService;
import com.chatapp.domain.entity.UserDevice;
import com.chatapp.infrastructure.mapper.UserDeviceMapper;
import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.MulticastMessage;
import com.google.firebase.messaging.Notification;
import java.io.FileInputStream;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;

@Service
@ConditionalOnProperty(prefix = "app.push", name = "provider", havingValue = "fcm")
public class FcmPushService implements PushService {
  private final UserDeviceMapper userDeviceMapper;

  public FcmPushService(
      UserDeviceMapper userDeviceMapper,
      @Value("${app.push.fcm.credentials-path}") String credentialsPath) {
    this.userDeviceMapper = userDeviceMapper;
    initFirebase(credentialsPath);
  }

  private void initFirebase(String credentialsPath) {
    try {
      if (FirebaseApp.getApps().isEmpty()) {
        GoogleCredentials credentials = GoogleCredentials.fromStream(new FileInputStream(credentialsPath));
        FirebaseOptions options = FirebaseOptions.builder().setCredentials(credentials).build();
        FirebaseApp.initializeApp(options);
      }
    } catch (Exception e) {
      // leave uninitialized; push will be no-op
    }
  }

  @Override
  public void pushToUsers(List<Long> userIds, String title, String body, Map<String, String> data) {
    if (userIds == null || userIds.isEmpty()) return;
    if (FirebaseApp.getApps().isEmpty()) return;

    List<UserDevice> devices = userDeviceMapper.selectList(
        new LambdaQueryWrapper<UserDevice>()
            .in(UserDevice::getUserId, userIds)
            .isNotNull(UserDevice::getPushToken));

    LinkedHashSet<String> tokens = new LinkedHashSet<>();
    for (UserDevice d : devices) {
      if (d.getPushToken() != null && !d.getPushToken().isBlank()) {
        tokens.add(d.getPushToken());
      }
    }
    if (tokens.isEmpty()) return;

    try {
      MulticastMessage.Builder builder = MulticastMessage.builder()
          .addAllTokens(new ArrayList<>(tokens))
          .putAllData(data);
      if (title != null && !title.isBlank()) {
        builder.setNotification(Notification.builder().setTitle(title).setBody(body == null ? "" : body).build());
      }
      MulticastMessage msg = builder.build();
      FirebaseMessaging.getInstance().sendEachForMulticast(msg);
    } catch (Exception ignored) {
      // ignore push failure
    }
  }
}
