package com.chatapp.common.error;

public enum ErrorCode {
  OK("OK", ""),
  BAD_REQUEST("COMMON_001", "Bad request"),
  UNAUTHORIZED("COMMON_002", "Unauthorized"),
  FORBIDDEN("COMMON_003", "Forbidden"),
  NOT_FOUND("COMMON_004", "Not found"),
  INTERNAL_ERROR("COMMON_500", "Internal server error"),

  AUTH_INVALID_CREDENTIALS("AUTH_001", "Invalid credentials"),
  AUTH_OTP_EXPIRED("AUTH_002", "OTP expired"),
  AUTH_OTP_INVALID("AUTH_003", "OTP invalid"),
  AUTH_DEVICE_REVOKED("AUTH_004", "Device revoked"),
  AUTH_RATE_LIMITED("AUTH_005", "Too many requests"),

  MSG_CONVERSATION_NOT_FOUND("MSG_001", "Conversation not found"),
  MSG_RECALL_EXPIRED("MSG_002", "Recall window expired"),
  MSG_NOT_MEMBER("MSG_003", "Not a conversation member");

  private final String code;
  private final String message;

  ErrorCode(String code, String message) {
    this.code = code;
    this.message = message;
  }

  public String getCode() {
    return code;
  }

  public String getMessage() {
    return message;
  }
}
