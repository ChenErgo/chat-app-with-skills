package com.chatapp.application.messaging;

import com.chatapp.domain.entity.Message;

public class SendResult {
  private final Message message;
  private final boolean duplicate;

  public SendResult(Message message, boolean duplicate) {
    this.message = message;
    this.duplicate = duplicate;
  }

  public Message getMessage() {
    return message;
  }

  public boolean isDuplicate() {
    return duplicate;
  }
}
