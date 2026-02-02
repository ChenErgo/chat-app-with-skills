package com.chatapp.api.group.dto;

import com.fasterxml.jackson.annotation.JsonAlias;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import java.util.List;

public class CreateGroupRequest {
  @NotBlank
  private String name;

  @JsonAlias({"avatar_media_id"})
  private Long avatarMediaId;

  @NotEmpty
  @JsonAlias({"member_ids"})
  private List<Long> memberIds;

  public String getName() {
    return name;
  }

  public void setName(String name) {
    this.name = name;
  }

  public Long getAvatarMediaId() {
    return avatarMediaId;
  }

  public void setAvatarMediaId(Long avatarMediaId) {
    this.avatarMediaId = avatarMediaId;
  }

  public List<Long> getMemberIds() {
    return memberIds;
  }

  public void setMemberIds(List<Long> memberIds) {
    this.memberIds = memberIds;
  }
}
