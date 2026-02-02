package com.chatapp.api.auth.dto;

import jakarta.validation.constraints.NotBlank;

public class LoginPasswordRequest {
  @NotBlank
  private String account;

  @NotBlank
  private String password;

  @NotBlank
  private String deviceId;

  @NotBlank
  private String platform;

  public String getAccount() {
    return account;
  }

  public void setAccount(String account) {
    this.account = account;
  }

  public String getPassword() {
    return password;
  }

  public void setPassword(String password) {
    this.password = password;
  }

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
}
