package com.chatapp.api.device.dto;

import jakarta.validation.constraints.NotBlank;

public class RevokeDeviceRequest {
  @NotBlank
  private String deviceId;

  public String getDeviceId() {
    return deviceId;
  }

  public void setDeviceId(String deviceId) {
    this.deviceId = deviceId;
  }
}
