package com.chatapp.application.friend;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.chatapp.common.error.ErrorCode;
import com.chatapp.common.exception.BusinessException;
import com.chatapp.domain.entity.FriendRelation;
import com.chatapp.domain.entity.FriendRequest;
import com.chatapp.domain.entity.User;
import com.chatapp.infrastructure.mapper.FriendRelationMapper;
import com.chatapp.infrastructure.mapper.FriendRequestMapper;
import com.chatapp.infrastructure.mapper.UserMapper;
import com.chatapp.domain.entity.UserProfile;
import com.chatapp.infrastructure.mapper.UserProfileMapper;
import com.chatapp.infrastructure.ws.WsSessionRegistry;
import com.chatapp.common.ws.WsResponse;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.HashMap;
import java.util.Map;
import com.baomidou.mybatisplus.core.toolkit.IdWorker;
import java.util.ArrayList;
import java.util.List;
import java.time.LocalDateTime;
import org.springframework.stereotype.Service;

@Service
public class FriendService {
  private final FriendRequestMapper friendRequestMapper;
  private final FriendRelationMapper friendRelationMapper;
  private final UserMapper userMapper;
  private final UserProfileMapper userProfileMapper;
  private final WsSessionRegistry sessionRegistry;
  private final ObjectMapper objectMapper = new ObjectMapper();

  public FriendService(
      FriendRequestMapper friendRequestMapper,
      FriendRelationMapper friendRelationMapper,
      UserMapper userMapper,
      UserProfileMapper userProfileMapper,
      WsSessionRegistry sessionRegistry) {
    this.friendRequestMapper = friendRequestMapper;
    this.friendRelationMapper = friendRelationMapper;
    this.userMapper = userMapper;
    this.userProfileMapper = userProfileMapper;
    this.sessionRegistry = sessionRegistry;
  }

  public Long request(Long fromUserId, Long toUserId) {
    if (fromUserId.equals(toUserId)) {
      throw new BusinessException(ErrorCode.BAD_REQUEST.getCode(), "Cannot add self");
    }
    User target = userMapper.selectById(toUserId);
    if (target == null) {
      throw new BusinessException(ErrorCode.NOT_FOUND);
    }
    FriendRelation existing = friendRelationMapper.selectOne(
        new LambdaQueryWrapper<FriendRelation>()
            .eq(FriendRelation::getUserId, fromUserId)
            .eq(FriendRelation::getFriendId, toUserId));
    if (existing != null && existing.getStatus() != null && existing.getStatus() == 1) {
      throw new BusinessException(ErrorCode.BAD_REQUEST.getCode(), "Already friends");
    }

    FriendRequest pending = friendRequestMapper.selectOne(
        new LambdaQueryWrapper<FriendRequest>()
            .eq(FriendRequest::getFromUserId, fromUserId)
            .eq(FriendRequest::getToUserId, toUserId)
            .eq(FriendRequest::getStatus, 0));
    if (pending != null) return pending.getId();

    FriendRequest reversePending = friendRequestMapper.selectOne(
        new LambdaQueryWrapper<FriendRequest>()
            .eq(FriendRequest::getFromUserId, toUserId)
            .eq(FriendRequest::getToUserId, fromUserId)
            .eq(FriendRequest::getStatus, 0));
    if (reversePending != null) {
      reversePending.setStatus(1);
      reversePending.setUpdatedAt(LocalDateTime.now());
      friendRequestMapper.updateById(reversePending);
      upsertRelation(fromUserId, toUserId, 1);
      upsertRelation(toUserId, fromUserId, 1);
      notifyFriendAccept(fromUserId, toUserId, reversePending.getId());
      notifyFriendAccept(toUserId, fromUserId, reversePending.getId());
      return reversePending.getId();
    }

    FriendRequest existingAny = friendRequestMapper.selectOne(
        new LambdaQueryWrapper<FriendRequest>()
            .eq(FriendRequest::getFromUserId, fromUserId)
            .eq(FriendRequest::getToUserId, toUserId));
    if (existingAny != null) {
      existingAny.setStatus(0);
      existingAny.setUpdatedAt(LocalDateTime.now());
      friendRequestMapper.updateById(existingAny);
      return existingAny.getId();
    }

    FriendRequest req = new FriendRequest();
    req.setId(IdWorker.getId());
    req.setFromUserId(fromUserId);
    req.setToUserId(toUserId);
    req.setStatus(0);
    req.setCreatedAt(LocalDateTime.now());
    req.setUpdatedAt(LocalDateTime.now());
    friendRequestMapper.insert(req);
    notifyFriendRequest(req.getId(), fromUserId, toUserId, req.getCreatedAt());
    return req.getId();
  }

  public void accept(Long userId, Long requestId) {
    FriendRequest req = friendRequestMapper.selectById(requestId);
    if (req == null) throw new BusinessException(ErrorCode.NOT_FOUND);
    if (!req.getToUserId().equals(userId)) throw new BusinessException(ErrorCode.FORBIDDEN);
    if (req.getStatus() != null && req.getStatus() == 1) {
      upsertRelation(req.getFromUserId(), req.getToUserId(), 1);
      upsertRelation(req.getToUserId(), req.getFromUserId(), 1);
      notifyFriendAccept(req.getFromUserId(), req.getToUserId(), req.getId());
      notifyFriendAccept(req.getToUserId(), req.getFromUserId(), req.getId());
      return;
    }

    req.setStatus(1);
    req.setUpdatedAt(LocalDateTime.now());
    friendRequestMapper.updateById(req);

    upsertRelation(req.getFromUserId(), req.getToUserId(), 1);
    upsertRelation(req.getToUserId(), req.getFromUserId(), 1);
    notifyFriendAccept(req.getFromUserId(), req.getToUserId(), req.getId());
    notifyFriendAccept(req.getToUserId(), req.getFromUserId(), req.getId());
  }

  public void block(Long userId, Long targetUserId) {
    upsertRelation(userId, targetUserId, 2);
  }

  public List<FriendRelation> list(Long userId) {
    return friendRelationMapper.selectList(
        new LambdaQueryWrapper<FriendRelation>()
            .eq(FriendRelation::getUserId, userId)
            .eq(FriendRelation::getStatus, 1));
  }

  public List<FriendRequest> listIncoming(Long userId, Integer status) {
    LambdaQueryWrapper<FriendRequest> wrapper =
        new LambdaQueryWrapper<FriendRequest>().eq(FriendRequest::getToUserId, userId);
    if (status != null) {
      wrapper.eq(FriendRequest::getStatus, status);
    }
    return friendRequestMapper.selectList(wrapper.orderByDesc(FriendRequest::getId));
  }

  private void upsertRelation(Long userId, Long friendId, int status) {
    FriendRelation relation = friendRelationMapper.selectOne(
        new LambdaQueryWrapper<FriendRelation>()
            .eq(FriendRelation::getUserId, userId)
            .eq(FriendRelation::getFriendId, friendId));
    boolean isNew = false;
    if (relation == null) {
      relation = new FriendRelation();
      relation.setId(IdWorker.getId());
      relation.setUserId(userId);
      relation.setFriendId(friendId);
      relation.setCreatedAt(LocalDateTime.now());
      isNew = true;
    }
    relation.setStatus(status);
    relation.setUpdatedAt(LocalDateTime.now());
    if (isNew) {
      friendRelationMapper.insert(relation);
    } else {
      friendRelationMapper.updateById(relation);
    }
  }

  private void notifyFriendRequest(Long requestId, Long fromUserId, Long toUserId, LocalDateTime createdAt) {
    WsResponse res = new WsResponse("friend_request", null, System.currentTimeMillis());
    res.put("request_id", requestId);
    res.put("from_user_id", fromUserId);
    res.put("created_at", createdAt == null ? null : createdAt.toString());
    Map<String, Object> user = buildUserPayload(fromUserId);
    if (user.get("user_name") != null) res.put("from_user_name", user.get("user_name"));
    if (user.get("account") != null) res.put("from_account", user.get("account"));
    if (user.get("avatar_media_id") != null) res.put("from_avatar_media_id", user.get("avatar_media_id"));
    sendWs(toUserId, res);
  }

  private void notifyFriendAccept(Long userId, Long friendId, Long requestId) {
    WsResponse res = new WsResponse("friend_accept", null, System.currentTimeMillis());
    res.put("request_id", requestId);
    Map<String, Object> user = buildUserPayload(friendId);
    res.put("user_id", friendId);
    if (user.get("user_name") != null) res.put("user_name", user.get("user_name"));
    if (user.get("account") != null) res.put("account", user.get("account"));
    if (user.get("avatar_media_id") != null) res.put("avatar_media_id", user.get("avatar_media_id"));
    sendWs(userId, res);
  }

  private Map<String, Object> buildUserPayload(Long userId) {
    Map<String, Object> res = new HashMap<>();
    User u = userMapper.selectById(userId);
    UserProfile p = userProfileMapper.selectById(userId);
    String name = p == null ? null : p.getNickname();
    String account = u == null ? null : u.getAccount();
    if (name == null || name.isBlank()) {
      name = account;
    }
    res.put("user_id", userId);
    if (name != null) res.put("user_name", name);
    if (account != null) res.put("account", account);
    if (p != null && p.getAvatarMediaId() != null) res.put("avatar_media_id", p.getAvatarMediaId());
    return res;
  }

  private void sendWs(Long userId, WsResponse res) {
    try {
      String text = objectMapper.writeValueAsString(res);
      sessionRegistry.sendToUser(userId, text);
    } catch (Exception ignored) {
    }
  }
}
