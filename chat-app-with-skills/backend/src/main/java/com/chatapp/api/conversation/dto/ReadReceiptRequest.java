package com.chatapp.api.conversation.dto;

import jakarta.validation.constraints.NotNull;

public class ReadReceiptRequest {
  @NotNull
  private Long lastSeq;

  public Long getLastSeq() {
    return lastSeq;
  }

  public void setLastSeq(Long lastSeq) {
    this.lastSeq = lastSeq;
  }
}
