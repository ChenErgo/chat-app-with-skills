package com.chatapp.api.feed;

import com.chatapp.api.feed.dto.CommentRequest;
import com.chatapp.api.feed.dto.CreatePostRequest;
import com.chatapp.api.feed.dto.FeedCommentDto;
import com.chatapp.api.feed.dto.FeedLikeDto;
import com.chatapp.api.feed.dto.TimelineItemDto;
import com.chatapp.api.feed.dto.TimelineResponse;
import com.chatapp.application.feed.FeedService;
import com.chatapp.common.api.ApiResponse;
import com.chatapp.common.context.AuthContext;
import com.chatapp.domain.entity.FeedMedia;
import com.chatapp.domain.entity.User;
import com.chatapp.domain.entity.UserProfile;
import com.chatapp.domain.entity.FeedPost;
import com.chatapp.domain.entity.FeedLike;
import com.chatapp.domain.entity.FeedComment;
import com.chatapp.infrastructure.mapper.UserMapper;
import com.chatapp.infrastructure.mapper.UserProfileMapper;
import jakarta.validation.Valid;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/feed")
public class FeedController {
  private final FeedService feedService;
  private final UserProfileMapper userProfileMapper;
  private final UserMapper userMapper;

  public FeedController(FeedService feedService, UserProfileMapper userProfileMapper, UserMapper userMapper) {
    this.feedService = feedService;
    this.userProfileMapper = userProfileMapper;
    this.userMapper = userMapper;
  }

  @PostMapping("/posts")
  public ApiResponse<Long> createPost(@Valid @RequestBody CreatePostRequest req) {
    Long userId = AuthContext.requireUserId();
    Long postId = feedService.createPost(userId, req.getContent(), req.getMediaIds(), req.getVisibility());
    return ApiResponse.ok(postId);
  }

  @GetMapping("/timeline")
  public ApiResponse<TimelineResponse> timeline(
      @RequestParam(value = "cursor", required = false) Long cursor,
      @RequestParam(value = "limit", defaultValue = "20") int limit) {
    Long userId = AuthContext.requireUserId();
    List<FeedPost> posts = feedService.listTimeline(userId, cursor, limit);
    List<TimelineItemDto> items = new ArrayList<>();
    DateTimeFormatter fmt = DateTimeFormatter.ISO_LOCAL_DATE_TIME;
    Set<Long> userIds = new HashSet<>();
    for (FeedPost p : posts) {
      if (p.getUserId() != null) userIds.add(p.getUserId());
    }
    Map<Long, String> nameMap = new HashMap<>();
    Map<Long, Long> avatarMap = new HashMap<>();
    if (!userIds.isEmpty()) {
      List<UserProfile> profiles = userProfileMapper.selectBatchIds(userIds);
      for (UserProfile p : profiles) {
        if (p == null) continue;
        if (p.getNickname() != null && !p.getNickname().isBlank()) {
          nameMap.put(p.getUserId(), p.getNickname());
        }
        if (p.getAvatarMediaId() != null) {
          avatarMap.put(p.getUserId(), p.getAvatarMediaId());
        }
      }
      List<Long> missing = new ArrayList<>();
      for (Long id : userIds) {
        if (!nameMap.containsKey(id)) missing.add(id);
      }
      if (!missing.isEmpty()) {
        List<User> users = userMapper.selectBatchIds(missing);
        for (User u : users) {
          if (u == null) continue;
          String name = u.getAccount();
          if (name == null || name.isBlank()) name = u.getEmail();
          if (name == null || name.isBlank()) name = u.getPhone();
          if (name != null && !name.isBlank()) {
            nameMap.put(u.getId(), name);
          }
        }
      }
    }
    for (FeedPost p : posts) {
      TimelineItemDto dto = new TimelineItemDto();
      dto.setPostId(p.getId());
      dto.setUserId(p.getUserId());
      String userName = p.getUserId() == null ? null : nameMap.get(p.getUserId());
      if (userName == null && p.getUserId() != null) {
        userName = "User " + p.getUserId();
      }
      dto.setUserName(userName);
      if (p.getUserId() != null) {
        dto.setAvatarMediaId(avatarMap.get(p.getUserId()));
      }
      dto.setContent(p.getContent());
      dto.setCreatedAt(p.getCreatedAt() == null ? null : p.getCreatedAt().format(fmt));
      List<FeedMedia> media = feedService.listMedia(p.getId());
      List<Long> mediaIds = new ArrayList<>();
      for (FeedMedia m : media) mediaIds.add(m.getMediaId());
      dto.setMediaIds(mediaIds);
      dto.setLiked(feedService.hasLiked(userId, p.getId()));
      dto.setLikeCount(feedService.countLikes(p.getId()));
      dto.setCommentCount(feedService.countComments(p.getId()));
      items.add(dto);
    }
    Long nextCursor = items.isEmpty() ? null : items.get(items.size() - 1).getPostId();
    return ApiResponse.ok(new TimelineResponse(items, nextCursor));
  }

  @GetMapping("/posts/{id}")
  public ApiResponse<TimelineItemDto> getPost(@PathVariable("id") Long postId) {
    Long userId = AuthContext.requireUserId();
    FeedPost p = feedService.getPost(postId);
    if (p == null || (p.getDeleted() != null && p.getDeleted() == 1)) {
      return ApiResponse.error("NOT_FOUND", "Post not found");
    }
    DateTimeFormatter fmt = DateTimeFormatter.ISO_LOCAL_DATE_TIME;
    TimelineItemDto dto = new TimelineItemDto();
    dto.setPostId(p.getId());
    dto.setUserId(p.getUserId());
    String userName = null;
    Long avatarMediaId = null;
    if (p.getUserId() != null) {
      UserProfile profile = userProfileMapper.selectById(p.getUserId());
      if (profile != null) {
        if (profile.getNickname() != null && !profile.getNickname().isBlank()) {
          userName = profile.getNickname();
        }
        avatarMediaId = profile.getAvatarMediaId();
      }
      if (userName == null || userName.isBlank()) {
        User u = userMapper.selectById(p.getUserId());
        if (u != null) {
          String name = u.getAccount();
          if (name == null || name.isBlank()) name = u.getEmail();
          if (name == null || name.isBlank()) name = u.getPhone();
          userName = name;
        }
      }
      if (userName == null || userName.isBlank()) {
        userName = "User " + p.getUserId();
      }
    }
    dto.setUserName(userName);
    dto.setAvatarMediaId(avatarMediaId);
    dto.setContent(p.getContent());
    dto.setCreatedAt(p.getCreatedAt() == null ? null : p.getCreatedAt().format(fmt));
    List<FeedMedia> media = feedService.listMedia(p.getId());
    List<Long> mediaIds = new ArrayList<>();
    for (FeedMedia m : media) mediaIds.add(m.getMediaId());
    dto.setMediaIds(mediaIds);
    dto.setLiked(feedService.hasLiked(userId, p.getId()));
    dto.setLikeCount(feedService.countLikes(p.getId()));
    dto.setCommentCount(feedService.countComments(p.getId()));
    return ApiResponse.ok(dto);
  }

  @PostMapping("/posts/{id}/comments")
  public ApiResponse<Void> comment(@PathVariable("id") Long postId, @Valid @RequestBody CommentRequest req) {
    Long userId = AuthContext.requireUserId();
    feedService.comment(userId, postId, req.getContent(), req.getReplyToCommentId());
    return ApiResponse.ok(null);
  }

  @GetMapping("/posts/{id}/comments")
  public ApiResponse<List<FeedCommentDto>> listComments(@PathVariable("id") Long postId) {
    AuthContext.requireUserId();
    List<FeedComment> comments = feedService.listComments(postId, 50);
    List<FeedCommentDto> res = new ArrayList<>();
    DateTimeFormatter fmt = DateTimeFormatter.ISO_LOCAL_DATE_TIME;

    Set<Long> userIds = new HashSet<>();
    for (FeedComment c : comments) {
      if (c.getUserId() != null) userIds.add(c.getUserId());
    }
    Map<Long, String> nameMap = new HashMap<>();
    if (!userIds.isEmpty()) {
      List<UserProfile> profiles = userProfileMapper.selectBatchIds(userIds);
      for (UserProfile p : profiles) {
        if (p != null && p.getNickname() != null && !p.getNickname().isBlank()) {
          nameMap.put(p.getUserId(), p.getNickname());
        }
      }
      List<Long> missing = new ArrayList<>();
      for (Long id : userIds) {
        if (!nameMap.containsKey(id)) missing.add(id);
      }
      if (!missing.isEmpty()) {
        List<User> users = userMapper.selectBatchIds(missing);
        for (User u : users) {
          if (u == null) continue;
          String name = u.getAccount();
          if (name == null || name.isBlank()) name = u.getEmail();
          if (name == null || name.isBlank()) name = u.getPhone();
          if (name != null && !name.isBlank()) {
            nameMap.put(u.getId(), name);
          }
        }
      }
    }

    for (FeedComment c : comments) {
      FeedCommentDto dto = new FeedCommentDto();
      dto.setId(c.getId());
      dto.setUserId(c.getUserId());
      String userName = c.getUserId() == null ? null : nameMap.get(c.getUserId());
      if (userName == null && c.getUserId() != null) {
        userName = "User " + c.getUserId();
      }
      dto.setUserName(userName);
      dto.setContent(c.getContent());
      dto.setReplyToCommentId(c.getReplyToCommentId());
      dto.setCreatedAt(c.getCreatedAt() == null ? null : c.getCreatedAt().format(fmt));
      res.add(dto);
    }
    return ApiResponse.ok(res);
  }

  @PostMapping("/posts/{id}/likes")
  public ApiResponse<Void> like(@PathVariable("id") Long postId) {
    Long userId = AuthContext.requireUserId();
    feedService.like(userId, postId);
    return ApiResponse.ok(null);
  }

  @DeleteMapping("/posts/{id}/likes")
  public ApiResponse<Void> unlike(@PathVariable("id") Long postId) {
    Long userId = AuthContext.requireUserId();
    feedService.unlike(userId, postId);
    return ApiResponse.ok(null);
  }

  @GetMapping("/posts/{id}/likes")
  public ApiResponse<List<FeedLikeDto>> listLikes(@PathVariable("id") Long postId) {
    AuthContext.requireUserId();
    List<FeedLike> likes = feedService.listLikes(postId, 50);
    List<FeedLikeDto> res = new ArrayList<>();
    DateTimeFormatter fmt = DateTimeFormatter.ISO_LOCAL_DATE_TIME;
    for (FeedLike l : likes) {
      FeedLikeDto dto = new FeedLikeDto();
      dto.setUserId(l.getUserId());
      dto.setCreatedAt(l.getCreatedAt() == null ? null : l.getCreatedAt().format(fmt));
      res.add(dto);
    }
    return ApiResponse.ok(res);
  }

  @DeleteMapping("/posts/{id}")
  public ApiResponse<Void> delete(@PathVariable("id") Long postId) {
    Long userId = AuthContext.requireUserId();
    feedService.deletePost(userId, postId);
    return ApiResponse.ok(null);
  }
}
