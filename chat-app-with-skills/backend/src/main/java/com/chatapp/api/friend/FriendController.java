package com.chatapp.api.friend;

import com.chatapp.api.friend.dto.FriendAcceptRequest;
import com.chatapp.api.friend.dto.FriendBlockRequest;
import com.chatapp.api.friend.dto.FriendDto;
import com.chatapp.api.friend.dto.FriendRequestCreate;
import com.chatapp.api.friend.dto.FriendRequestDto;
import com.chatapp.application.friend.FriendService;
import com.chatapp.common.api.ApiResponse;
import com.chatapp.common.context.AuthContext;
import com.chatapp.domain.entity.FriendRelation;
import com.chatapp.domain.entity.FriendRequest;
import com.chatapp.domain.entity.User;
import com.chatapp.domain.entity.UserProfile;
import com.chatapp.infrastructure.mapper.UserMapper;
import com.chatapp.infrastructure.mapper.UserProfileMapper;
import jakarta.validation.Valid;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import java.time.format.DateTimeFormatter;
import org.springframework.web.bind.annotation.RequestParam;

@RestController
@RequestMapping("/friends")
public class FriendController {
  private final FriendService friendService;
  private final UserProfileMapper userProfileMapper;
  private final UserMapper userMapper;

  public FriendController(FriendService friendService, UserProfileMapper userProfileMapper, UserMapper userMapper) {
    this.friendService = friendService;
    this.userProfileMapper = userProfileMapper;
    this.userMapper = userMapper;
  }

  @PostMapping("/request")
  public ApiResponse<Map<String, Object>> request(@Valid @RequestBody FriendRequestCreate req) {
    Long userId = AuthContext.requireUserId();
    Long requestId = friendService.request(userId, req.getToUserId());
    Map<String, Object> res = new HashMap<>();
    res.put("request_id", requestId);
    return ApiResponse.ok(res);
  }

  @PostMapping("/accept")
  public ApiResponse<Map<String, Object>> accept(@Valid @RequestBody FriendAcceptRequest req) {
    Long userId = AuthContext.requireUserId();
    friendService.accept(userId, req.getRequestId());
    Map<String, Object> res = new HashMap<>();
    res.put("ok", true);
    return ApiResponse.ok(res);
  }

  @PostMapping("/block")
  public ApiResponse<Map<String, Object>> block(@Valid @RequestBody FriendBlockRequest req) {
    Long userId = AuthContext.requireUserId();
    friendService.block(userId, req.getUserId());
    Map<String, Object> res = new HashMap<>();
    res.put("ok", true);
    return ApiResponse.ok(res);
  }

  @GetMapping
  public ApiResponse<List<FriendDto>> list() {
    Long userId = AuthContext.requireUserId();
    List<FriendRelation> list = friendService.list(userId);
    List<Long> ids = new ArrayList<>();
    for (FriendRelation r : list) {
      if (r.getFriendId() != null) ids.add(r.getFriendId());
    }
    Map<Long, UserProfile> profileMap = new HashMap<>();
    if (!ids.isEmpty()) {
      for (UserProfile p : userProfileMapper.selectBatchIds(ids)) {
        profileMap.put(p.getUserId(), p);
      }
    }
    Map<Long, User> userMap = new HashMap<>();
    if (!ids.isEmpty()) {
      for (User u : userMapper.selectBatchIds(ids)) {
        userMap.put(u.getId(), u);
      }
    }
    List<FriendDto> res = new ArrayList<>();
    for (FriendRelation r : list) {
      UserProfile profile = profileMap.get(r.getFriendId());
      User user = userMap.get(r.getFriendId());
      String name = profile == null ? null : profile.getNickname();
      String account = user == null ? null : user.getAccount();
      Long avatarId = profile == null ? null : profile.getAvatarMediaId();
      if (name == null || name.isBlank()) {
        name = account;
      }
      res.add(new FriendDto(r.getFriendId(), r.getRemark(), name, account, avatarId));
    }
    return ApiResponse.ok(res);
  }

  @GetMapping("/requests")
  public ApiResponse<List<FriendRequestDto>> listRequests(@RequestParam(value = "status", required = false) Integer status) {
    Long userId = AuthContext.requireUserId();
    List<FriendRequest> list = friendService.listIncoming(userId, status);
    List<Long> ids = new ArrayList<>();
    for (FriendRequest r : list) {
      if (r.getFromUserId() != null) ids.add(r.getFromUserId());
    }
    Map<Long, UserProfile> profileMap = new HashMap<>();
    if (!ids.isEmpty()) {
      for (UserProfile p : userProfileMapper.selectBatchIds(ids)) {
        profileMap.put(p.getUserId(), p);
      }
    }
    Map<Long, User> userMap = new HashMap<>();
    if (!ids.isEmpty()) {
      for (User u : userMapper.selectBatchIds(ids)) {
        userMap.put(u.getId(), u);
      }
    }
    List<FriendRequestDto> res = new ArrayList<>();
    DateTimeFormatter fmt = DateTimeFormatter.ISO_LOCAL_DATE_TIME;
    for (FriendRequest r : list) {
      String createdAt = r.getCreatedAt() == null ? null : r.getCreatedAt().format(fmt);
      UserProfile profile = profileMap.get(r.getFromUserId());
      User user = userMap.get(r.getFromUserId());
      String name = profile == null ? null : profile.getNickname();
      String account = user == null ? null : user.getAccount();
      Long avatarId = profile == null ? null : profile.getAvatarMediaId();
      if (name == null || name.isBlank()) {
        name = account;
      }
      res.add(new FriendRequestDto(
          r.getId(), r.getFromUserId(), r.getToUserId(), r.getStatus(), createdAt,
          name, account, avatarId));
    }
    return ApiResponse.ok(res);
  }
}
