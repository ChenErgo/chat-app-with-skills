package com.chatapp.api.friend.dto;

public class FriendDto {
  private Long userId;
  private String remark;
  private String userName;
  private String account;
  private Long avatarMediaId;

  public FriendDto() {}

  public FriendDto(Long userId, String remark, String userName, String account, Long avatarMediaId) {
    this.userId = userId;
    this.remark = remark;
    this.userName = userName;
    this.account = account;
    this.avatarMediaId = avatarMediaId;
  }

  public Long getUserId() {
    return userId;
  }

  public void setUserId(Long userId) {
    this.userId = userId;
  }

  public String getRemark() {
    return remark;
  }

  public void setRemark(String remark) {
    this.remark = remark;
  }

  public String getUserName() {
    return userName;
  }

  public void setUserName(String userName) {
    this.userName = userName;
  }

  public String getAccount() {
    return account;
  }

  public void setAccount(String account) {
    this.account = account;
  }

  public Long getAvatarMediaId() {
    return avatarMediaId;
  }

  public void setAvatarMediaId(Long avatarMediaId) {
    this.avatarMediaId = avatarMediaId;
  }
}
