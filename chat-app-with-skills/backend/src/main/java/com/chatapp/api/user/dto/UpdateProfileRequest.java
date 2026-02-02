package com.chatapp.api.user.dto;

public class UpdateProfileRequest {
  private String nickname;
  private Long avatarMediaId;
  private String bio;
  private Integer gender;
  private String region;

  public String getNickname() {
    return nickname;
  }

  public void setNickname(String nickname) {
    this.nickname = nickname;
  }

  public Long getAvatarMediaId() {
    return avatarMediaId;
  }

  public void setAvatarMediaId(Long avatarMediaId) {
    this.avatarMediaId = avatarMediaId;
  }

  public String getBio() {
    return bio;
  }

  public void setBio(String bio) {
    this.bio = bio;
  }

  public Integer getGender() {
    return gender;
  }

  public void setGender(Integer gender) {
    this.gender = gender;
  }

  public String getRegion() {
    return region;
  }

  public void setRegion(String region) {
    this.region = region;
  }
}
