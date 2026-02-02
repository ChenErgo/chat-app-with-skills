package com.chatapp.api.auth.dto;

import jakarta.validation.constraints.NotBlank;

public class SendOtpRequest {
  @NotBlank
  private String account;

  @NotBlank
  private String type; // phone or email

  public String getAccount() {
    return account;
  }

  public void setAccount(String account) {
    this.account = account;
  }

  public String getType() {
    return type;
  }

  public void setType(String type) {
    this.type = type;
  }
}
