package com.chatapp.api.conversation.dto;

import java.util.List;

public class MessagePage {
  private List<MessageDto> items;
  private Long nextCursor;

  public MessagePage() {}

  public MessagePage(List<MessageDto> items, Long nextCursor) {
    this.items = items;
    this.nextCursor = nextCursor;
  }

  public List<MessageDto> getItems() {
    return items;
  }

  public void setItems(List<MessageDto> items) {
    this.items = items;
  }

  public Long getNextCursor() {
    return nextCursor;
  }

  public void setNextCursor(Long nextCursor) {
    this.nextCursor = nextCursor;
  }
}
