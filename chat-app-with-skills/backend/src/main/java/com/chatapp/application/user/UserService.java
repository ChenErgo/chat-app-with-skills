package com.chatapp.application.user;

import com.chatapp.api.user.dto.UpdateProfileRequest;
import com.chatapp.api.user.dto.UserProfileDto;
import com.chatapp.common.error.ErrorCode;
import com.chatapp.common.exception.BusinessException;
import com.chatapp.domain.entity.User;
import com.chatapp.domain.entity.UserProfile;
import com.chatapp.infrastructure.mapper.UserMapper;
import com.chatapp.infrastructure.mapper.UserProfileMapper;
import org.springframework.stereotype.Service;

@Service
public class UserService {
  private final UserMapper userMapper;
  private final UserProfileMapper userProfileMapper;

  public UserService(UserMapper userMapper, UserProfileMapper userProfileMapper) {
    this.userMapper = userMapper;
    this.userProfileMapper = userProfileMapper;
  }

  public UserProfileDto getProfile(Long userId) {
    User user = userMapper.selectById(userId);
    if (user == null) throw new BusinessException(ErrorCode.NOT_FOUND);
    UserProfile profile = userProfileMapper.selectById(userId);
    if (profile == null) {
      profile = new UserProfile();
      profile.setUserId(userId);
      userProfileMapper.insert(profile);
    }
    return new UserProfileDto(
        userId,
        profile.getNickname(),
        profile.getAvatarMediaId(),
        profile.getBio(),
        profile.getGender(),
        profile.getRegion());
  }

  public UserProfileDto updateProfile(Long userId, UpdateProfileRequest req) {
    UserProfile profile = userProfileMapper.selectById(userId);
    if (profile == null) {
      profile = new UserProfile();
      profile.setUserId(userId);
    }
    if (req.getNickname() != null) profile.setNickname(req.getNickname());
    if (req.getAvatarMediaId() != null) profile.setAvatarMediaId(req.getAvatarMediaId());
    if (req.getBio() != null) profile.setBio(req.getBio());
    if (req.getGender() != null) profile.setGender(req.getGender());
    if (req.getRegion() != null) profile.setRegion(req.getRegion());

    if (profile.getUserId() == null) profile.setUserId(userId);
    if (userProfileMapper.selectById(userId) == null) {
      userProfileMapper.insert(profile);
    } else {
      userProfileMapper.updateById(profile);
    }
    return new UserProfileDto(
        userId,
        profile.getNickname(),
        profile.getAvatarMediaId(),
        profile.getBio(),
        profile.getGender(),
        profile.getRegion());
  }
}
