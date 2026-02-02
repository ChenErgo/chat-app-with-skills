package com.chatapp.api.conversation.dto;

import jakarta.validation.constraints.NotNull;

public class DeliveredRequest {
  @NotNull
  private Long messageId;

  public Long getMessageId() {
    return messageId;
  }

  public void setMessageId(Long messageId) {
    this.messageId = messageId;
  }
}
