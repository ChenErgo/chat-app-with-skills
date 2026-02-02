package com.chatapp.api.conversation.dto;

import java.util.List;

public class SyncResponse {
  private Long conversationId;
  private List<MessageDto> items;
  private Long nextSeq;

  public SyncResponse() {}

  public SyncResponse(Long conversationId, List<MessageDto> items, Long nextSeq) {
    this.conversationId = conversationId;
    this.items = items;
    this.nextSeq = nextSeq;
  }

  public Long getConversationId() {
    return conversationId;
  }

  public void setConversationId(Long conversationId) {
    this.conversationId = conversationId;
  }

  public List<MessageDto> getItems() {
    return items;
  }

  public void setItems(List<MessageDto> items) {
    this.items = items;
  }

  public Long getNextSeq() {
    return nextSeq;
  }

  public void setNextSeq(Long nextSeq) {
    this.nextSeq = nextSeq;
  }
}
