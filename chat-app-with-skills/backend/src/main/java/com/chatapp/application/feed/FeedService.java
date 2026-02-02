package com.chatapp.application.feed;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.chatapp.domain.entity.FeedComment;
import com.chatapp.domain.entity.FeedInbox;
import com.chatapp.domain.entity.FeedLike;
import com.chatapp.domain.entity.FeedMedia;
import com.chatapp.domain.entity.FeedPost;
import com.chatapp.common.error.ErrorCode;
import com.chatapp.common.exception.BusinessException;
import com.chatapp.infrastructure.mapper.FeedCommentMapper;
import com.chatapp.infrastructure.mapper.FeedInboxMapper;
import com.chatapp.infrastructure.mapper.FeedLikeMapper;
import com.chatapp.infrastructure.mapper.FeedMediaMapper;
import com.chatapp.infrastructure.mapper.FeedPostMapper;
import com.chatapp.infrastructure.mapper.FriendRelationMapper;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import org.springframework.stereotype.Service;

@Service
public class FeedService {
  private final FeedPostMapper feedPostMapper;
  private final FeedMediaMapper feedMediaMapper;
  private final FeedInboxMapper feedInboxMapper;
  private final FeedCommentMapper feedCommentMapper;
  private final FeedLikeMapper feedLikeMapper;
  private final FriendRelationMapper friendRelationMapper;

  public FeedService(
      FeedPostMapper feedPostMapper,
      FeedMediaMapper feedMediaMapper,
      FeedInboxMapper feedInboxMapper,
      FeedCommentMapper feedCommentMapper,
      FeedLikeMapper feedLikeMapper,
      FriendRelationMapper friendRelationMapper) {
    this.feedPostMapper = feedPostMapper;
    this.feedMediaMapper = feedMediaMapper;
    this.feedInboxMapper = feedInboxMapper;
    this.feedCommentMapper = feedCommentMapper;
    this.feedLikeMapper = feedLikeMapper;
    this.friendRelationMapper = friendRelationMapper;
  }

  public Long createPost(Long userId, String content, List<Long> mediaIds, Integer visibility) {
    FeedPost post = new FeedPost();
    post.setUserId(userId);
    post.setContent(content);
    post.setVisibility(visibility == null ? 0 : visibility);
    post.setDeleted(0);
    post.setCreatedAt(LocalDateTime.now());
    feedPostMapper.insert(post);

    List<Long> safeMediaIds = mediaIds;
    if (safeMediaIds != null && safeMediaIds.size() > 18) {
      safeMediaIds = safeMediaIds.subList(0, 18);
    }
    if (safeMediaIds != null) {
      int order = 0;
      for (Long mid : safeMediaIds) {
        FeedMedia fm = new FeedMedia();
        fm.setPostId(post.getId());
        fm.setMediaId(mid);
        fm.setSortOrder(order++);
        fm.setCreatedAt(LocalDateTime.now());
        feedMediaMapper.insert(fm);
      }
    }

    fanoutToFriends(userId, post.getId());
    return post.getId();
  }

  private void fanoutToFriends(Long userId, Long postId) {
    List<Long> followers = listFriendIds(userId);
    // include self
    followers.add(userId);
    for (Long fid : followers) {
      FeedInbox inbox = new FeedInbox();
      inbox.setUserId(fid);
      inbox.setPostId(postId);
      inbox.setCreatedAt(LocalDateTime.now());
      try {
        feedInboxMapper.insert(inbox);
      } catch (Exception ignored) {
        // ignore duplicate
      }
    }
  }

  private List<Long> listFriendIds(Long userId) {
    var relations = friendRelationMapper.selectList(
        new LambdaQueryWrapper<com.chatapp.domain.entity.FriendRelation>()
            .eq(com.chatapp.domain.entity.FriendRelation::getUserId, userId)
            .eq(com.chatapp.domain.entity.FriendRelation::getStatus, 1));
    List<Long> ids = new ArrayList<>();
    for (var r : relations) {
      ids.add(r.getFriendId());
    }
    return ids;
  }

  public List<FeedPost> listTimeline(Long userId, Long cursor, int limit) {
    LambdaQueryWrapper<FeedInbox> iw = new LambdaQueryWrapper<FeedInbox>()
        .eq(FeedInbox::getUserId, userId)
        .orderByDesc(FeedInbox::getPostId)
        .last("limit " + limit);
    if (cursor != null && cursor > 0) {
      iw.lt(FeedInbox::getPostId, cursor);
    }
    List<FeedInbox> inbox = feedInboxMapper.selectList(iw);
    if (inbox.isEmpty()) return new ArrayList<>();
    List<Long> postIds = new ArrayList<>();
    for (FeedInbox i : inbox) {
      postIds.add(i.getPostId());
    }
    List<FeedPost> posts = feedPostMapper.selectBatchIds(postIds);
    List<FeedPost> filtered = new ArrayList<>();
    for (FeedPost p : posts) {
      if (p.getDeleted() == null || p.getDeleted() == 0) {
        filtered.add(p);
      }
    }
    return filtered;
  }

  public FeedPost getPost(Long postId) {
    return feedPostMapper.selectById(postId);
  }

  public List<FeedMedia> listMedia(Long postId) {
    return feedMediaMapper.selectList(new LambdaQueryWrapper<FeedMedia>().eq(FeedMedia::getPostId, postId));
  }

  public List<FeedComment> listComments(Long postId, int limit) {
    return feedCommentMapper.selectList(
        new LambdaQueryWrapper<FeedComment>()
            .eq(FeedComment::getPostId, postId)
            .eq(FeedComment::getDeleted, 0)
            .orderByAsc(FeedComment::getCreatedAt)
            .last("limit " + limit));
  }

  public boolean hasLiked(Long userId, Long postId) {
    FeedLike like = feedLikeMapper.selectOne(
        new LambdaQueryWrapper<FeedLike>().eq(FeedLike::getPostId, postId).eq(FeedLike::getUserId, userId));
    return like != null;
  }

  public long countLikes(Long postId) {
    return feedLikeMapper.selectCount(new LambdaQueryWrapper<FeedLike>().eq(FeedLike::getPostId, postId));
  }

  public long countComments(Long postId) {
    return feedCommentMapper.selectCount(
        new LambdaQueryWrapper<FeedComment>().eq(FeedComment::getPostId, postId).eq(FeedComment::getDeleted, 0));
  }

  public List<FeedLike> listLikes(Long postId, int limit) {
    return feedLikeMapper.selectList(
        new LambdaQueryWrapper<FeedLike>()
            .eq(FeedLike::getPostId, postId)
            .orderByAsc(FeedLike::getCreatedAt)
            .last("limit " + limit));
  }

  public void comment(Long userId, Long postId, String content, Long replyToCommentId) {
    FeedPost post = feedPostMapper.selectById(postId);
    if (post == null || post.getDeleted() != null && post.getDeleted() == 1) {
      throw new BusinessException(ErrorCode.NOT_FOUND);
    }
    FeedComment comment = new FeedComment();
    comment.setPostId(postId);
    comment.setUserId(userId);
    comment.setReplyToCommentId(replyToCommentId);
    comment.setContent(content);
    comment.setDeleted(0);
    comment.setCreatedAt(LocalDateTime.now());
    feedCommentMapper.insert(comment);
  }

  public void like(Long userId, Long postId) {
    FeedPost post = feedPostMapper.selectById(postId);
    if (post == null || post.getDeleted() != null && post.getDeleted() == 1) {
      throw new BusinessException(ErrorCode.NOT_FOUND);
    }
    FeedLike exist = feedLikeMapper.selectOne(
        new LambdaQueryWrapper<FeedLike>().eq(FeedLike::getPostId, postId).eq(FeedLike::getUserId, userId));
    if (exist == null) {
      FeedLike like = new FeedLike();
      like.setPostId(postId);
      like.setUserId(userId);
      like.setCreatedAt(LocalDateTime.now());
      feedLikeMapper.insert(like);
    }
  }

  public void unlike(Long userId, Long postId) {
    FeedPost post = feedPostMapper.selectById(postId);
    if (post == null || post.getDeleted() != null && post.getDeleted() == 1) {
      throw new BusinessException(ErrorCode.NOT_FOUND);
    }
    feedLikeMapper.delete(new LambdaQueryWrapper<FeedLike>().eq(FeedLike::getPostId, postId).eq(FeedLike::getUserId, userId));
  }

  public void deletePost(Long userId, Long postId) {
    FeedPost post = feedPostMapper.selectById(postId);
    if (post == null) {
      throw new BusinessException(ErrorCode.NOT_FOUND);
    }
    if (!post.getUserId().equals(userId)) {
      throw new BusinessException(ErrorCode.FORBIDDEN);
    }
    post.setDeleted(1);
    feedPostMapper.updateById(post);
  }
}
