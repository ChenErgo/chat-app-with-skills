package com.chatapp.api.auth.dto;

import jakarta.validation.constraints.NotBlank;

public class RefreshTokenRequest {
  @NotBlank
  private String refreshToken;

  @NotBlank
  private String deviceId;

  public String getRefreshToken() {
    return refreshToken;
  }

  public void setRefreshToken(String refreshToken) {
    this.refreshToken = refreshToken;
  }

  public String getDeviceId() {
    return deviceId;
  }

  public void setDeviceId(String deviceId) {
    this.deviceId = deviceId;
  }
}
