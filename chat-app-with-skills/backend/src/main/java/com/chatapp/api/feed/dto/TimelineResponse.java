package com.chatapp.api.feed.dto;

import java.util.List;

public class TimelineResponse {
  private List<TimelineItemDto> items;
  private Long nextCursor;

  public TimelineResponse() {}

  public TimelineResponse(List<TimelineItemDto> items, Long nextCursor) {
    this.items = items;
    this.nextCursor = nextCursor;
  }

  public List<TimelineItemDto> getItems() {
    return items;
  }

  public void setItems(List<TimelineItemDto> items) {
    this.items = items;
  }

  public Long getNextCursor() {
    return nextCursor;
  }

  public void setNextCursor(Long nextCursor) {
    this.nextCursor = nextCursor;
  }
}
