package com.chatapp.api.friend.dto;

import com.fasterxml.jackson.annotation.JsonAlias;
import jakarta.validation.constraints.NotNull;

public class FriendRequestCreate {
  @NotNull
  @JsonAlias({"to_user_id"})
  private Long toUserId;

  public Long getToUserId() {
    return toUserId;
  }

  public void setToUserId(Long toUserId) {
    this.toUserId = toUserId;
  }
}
