package com.chatapp.common.context;

import com.chatapp.common.error.ErrorCode;
import com.chatapp.common.exception.BusinessException;

public final class AuthContext {
  private static final ThreadLocal<Long> USER_ID = new ThreadLocal<>();
  private static final ThreadLocal<String> DEVICE_ID = new ThreadLocal<>();

  private AuthContext() {}

  public static void set(Long userId, String deviceId) {
    USER_ID.set(userId);
    DEVICE_ID.set(deviceId);
  }

  public static Long getUserId() {
    return USER_ID.get();
  }

  public static String getDeviceId() {
    return DEVICE_ID.get();
  }

  public static Long requireUserId() {
    Long userId = USER_ID.get();
    if (userId == null) {
      throw new BusinessException(ErrorCode.UNAUTHORIZED);
    }
    return userId;
  }

  public static void clear() {
    USER_ID.remove();
    DEVICE_ID.remove();
  }
}
