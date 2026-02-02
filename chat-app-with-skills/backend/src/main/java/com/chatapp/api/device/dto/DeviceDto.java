package com.chatapp.api.device.dto;

public class DeviceDto {
  private String deviceId;
  private String platform;
  private String lastSeen;

  public DeviceDto() {}

  public DeviceDto(String deviceId, String platform, String lastSeen) {
    this.deviceId = deviceId;
    this.platform = platform;
    this.lastSeen = lastSeen;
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

  public String getLastSeen() {
    return lastSeen;
  }

  public void setLastSeen(String lastSeen) {
    this.lastSeen = lastSeen;
  }
}
