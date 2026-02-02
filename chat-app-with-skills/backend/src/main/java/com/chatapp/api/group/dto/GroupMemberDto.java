package com.chatapp.api.group.dto;

public class GroupMemberDto {
  private Long userId;
  private Integer role;
  private String joinAt;

  public Long getUserId() {
    return userId;
  }

  public void setUserId(Long userId) {
    this.userId = userId;
  }

  public Integer getRole() {
    return role;
  }

  public void setRole(Integer role) {
    this.role = role;
  }

  public String getJoinAt() {
    return joinAt;
  }

  public void setJoinAt(String joinAt) {
    this.joinAt = joinAt;
  }
}
