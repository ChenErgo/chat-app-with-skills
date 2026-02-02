package com.chatapp.api.feed.dto;

import com.fasterxml.jackson.annotation.JsonAlias;
import jakarta.validation.constraints.NotBlank;
import java.util.List;

public class CreatePostRequest {
  @NotBlank
  private String content;

  @JsonAlias({"media_ids"})
  private List<Long> mediaIds;

  private Integer visibility; // 0: friends, 1: private, 2: custom

  public String getContent() {
    return content;
  }

  public void setContent(String content) {
    this.content = content;
  }

  public List<Long> getMediaIds() {
    return mediaIds;
  }

  public void setMediaIds(List<Long> mediaIds) {
    this.mediaIds = mediaIds;
  }

  public Integer getVisibility() {
    return visibility;
  }

  public void setVisibility(Integer visibility) {
    this.visibility = visibility;
  }
}
