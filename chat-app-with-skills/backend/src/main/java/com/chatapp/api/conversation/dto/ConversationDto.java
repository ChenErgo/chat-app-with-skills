package com.chatapp.api.conversation.dto;

public class ConversationDto {
  private Long id;
  private Integer type;
  private Long lastMessageId;
  private String lastMessageAt;
  private Long groupId;
  private String lastMessageText;
  private Integer unread;

  public ConversationDto() {}

  public ConversationDto(Long id, Integer type, Long lastMessageId, String lastMessageAt) {
    this.id = id;
    this.type = type;
    this.lastMessageId = lastMessageId;
    this.lastMessageAt = lastMessageAt;
  }

  public Long getId() {
    return id;
  }

  public void setId(Long id) {
    this.id = id;
  }

  public Integer getType() {
    return type;
  }

  public void setType(Integer type) {
    this.type = type;
  }

  public Long getLastMessageId() {
    return lastMessageId;
  }

  public void setLastMessageId(Long lastMessageId) {
    this.lastMessageId = lastMessageId;
  }

  public String getLastMessageAt() {
    return lastMessageAt;
  }

  public void setLastMessageAt(String lastMessageAt) {
    this.lastMessageAt = lastMessageAt;
  }

  public Long getGroupId() {
    return groupId;
  }

  public void setGroupId(Long groupId) {
    this.groupId = groupId;
  }

  public String getLastMessageText() {
    return lastMessageText;
  }

  public void setLastMessageText(String lastMessageText) {
    this.lastMessageText = lastMessageText;
  }

  public Integer getUnread() {
    return unread;
  }

  public void setUnread(Integer unread) {
    this.unread = unread;
  }
}
