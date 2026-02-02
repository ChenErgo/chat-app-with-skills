package com.chatapp.api.device.dto;

import jakarta.validation.constraints.NotBlank;

public class PushTokenRequest {
  @NotBlank
  private String deviceId;

  @NotBlank
  private String platform;

  @NotBlank
  private String pushToken;

  public String getDeviceId() {
    return deviceId;
  }

  public void setDeviceId(String deviceId) {
    this.deviceId = deviceId;
  }

  public String getPlatform() {
    return platform;
  }

  public void setPlatform(String platform) {
    this.platform = platform;
  }

  public String getPushToken() {
    return pushToken;
  }

  public void setPushToken(String pushToken) {
    this.pushToken = pushToken;
  }
}
