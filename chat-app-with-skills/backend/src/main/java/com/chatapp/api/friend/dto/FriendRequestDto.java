package com.chatapp.api.friend.dto;

public class FriendRequestDto {
  private Long id;
  private Long fromUserId;
  private Long toUserId;
  private Integer status;
  private String createdAt;
  private String fromUserName;
  private String fromAccount;
  private Long fromAvatarMediaId;

  public FriendRequestDto() {}

  public FriendRequestDto(Long id, Long fromUserId, Long toUserId, Integer status, String createdAt,
                          String fromUserName, String fromAccount, Long fromAvatarMediaId) {
    this.id = id;
    this.fromUserId = fromUserId;
    this.toUserId = toUserId;
    this.status = status;
    this.createdAt = createdAt;
    this.fromUserName = fromUserName;
    this.fromAccount = fromAccount;
    this.fromAvatarMediaId = fromAvatarMediaId;
  }

  public Long getId() {
    return id;
  }

  public void setId(Long id) {
    this.id = id;
  }

  public Long getFromUserId() {
    return fromUserId;
  }

  public void setFromUserId(Long fromUserId) {
    this.fromUserId = fromUserId;
  }

  public Long getToUserId() {
    return toUserId;
  }

  public void setToUserId(Long toUserId) {
    this.toUserId = toUserId;
  }

  public Integer getStatus() {
    return status;
  }

  public void setStatus(Integer status) {
    this.status = status;
  }

  public String getCreatedAt() {
    return createdAt;
  }

  public void setCreatedAt(String createdAt) {
    this.createdAt = createdAt;
  }

  public String getFromUserName() {
    return fromUserName;
  }

  public void setFromUserName(String fromUserName) {
    this.fromUserName = fromUserName;
  }

  public String getFromAccount() {
    return fromAccount;
  }

  public void setFromAccount(String fromAccount) {
    this.fromAccount = fromAccount;
  }

  public Long getFromAvatarMediaId() {
    return fromAvatarMediaId;
  }

  public void setFromAvatarMediaId(Long fromAvatarMediaId) {
    this.fromAvatarMediaId = fromAvatarMediaId;
  }
}
