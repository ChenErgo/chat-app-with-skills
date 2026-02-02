package com.chatapp.common.api;

import com.chatapp.common.context.RequestIdHolder;

public class ApiResponse<T> {
  private String code;
  private String message;
  private String requestId;
  private T data;

  public ApiResponse() {}

  public ApiResponse(String code, String message, String requestId, T data) {
    this.code = code;
    this.message = message;
    this.requestId = requestId;
    this.data = data;
  }

  public static <T> ApiResponse<T> ok(T data) {
    return new ApiResponse<>("OK", "", RequestIdHolder.get(), data);
  }

  public static <T> ApiResponse<T> error(String code, String message) {
    return new ApiResponse<>(code, message, RequestIdHolder.get(), null);
  }

  public String getCode() {
    return code;
  }

  public void setCode(String code) {
    this.code = code;
  }

  public String getMessage() {
    return message;
  }

  public void setMessage(String message) {
    this.message = message;
  }

  public String getRequestId() {
    return requestId;
  }

  public void setRequestId(String requestId) {
    this.requestId = requestId;
  }

  public T getData() {
    return data;
  }

  public void setData(T data) {
    this.data = data;
  }
}
