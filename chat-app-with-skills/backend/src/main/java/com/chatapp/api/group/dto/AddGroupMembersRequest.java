package com.chatapp.api.group.dto;

import com.fasterxml.jackson.annotation.JsonAlias;
import jakarta.validation.constraints.NotEmpty;
import java.util.List;

public class AddGroupMembersRequest {
  @NotEmpty
  @JsonAlias({"user_ids"})
  private List<Long> userIds;

  public List<Long> getUserIds() {
    return userIds;
  }

  public void setUserIds(List<Long> userIds) {
    this.userIds = userIds;
  }
}
