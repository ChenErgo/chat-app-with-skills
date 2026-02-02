package com.chatapp.api.friend.dto;

import com.fasterxml.jackson.annotation.JsonAlias;
import jakarta.validation.constraints.NotNull;

public class FriendAcceptRequest {
  @NotNull
  @JsonAlias({"request_id"})
  private Long requestId;

  public Long getRequestId() {
    return requestId;
  }

  public void setRequestId(Long requestId) {
    this.requestId = requestId;
  }
}
