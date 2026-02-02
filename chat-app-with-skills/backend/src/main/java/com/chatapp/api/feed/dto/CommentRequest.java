package com.chatapp.api.feed.dto;

import jakarta.validation.constraints.NotBlank;

public class CommentRequest {
  @NotBlank
  private String content;

  private Long replyToCommentId;

  public String getContent() {
    return content;
  }

  public void setContent(String content) {
    this.content = content;
  }

  public Long getReplyToCommentId() {
    return replyToCommentId;
  }

  public void setReplyToCommentId(Long replyToCommentId) {
    this.replyToCommentId = replyToCommentId;
  }
}
