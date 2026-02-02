package com.chatapp.api.group.dto;

import com.fasterxml.jackson.annotation.JsonAlias;

public class UpdateGroupRequest {
  private String name;
  @JsonAlias({"avatar_media_id"})
  private Long avatarMediaId;
  private String notice;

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

  public String getNotice() {
    return notice;
  }

  public void setNotice(String notice) {
    this.notice = notice;
  }
}
