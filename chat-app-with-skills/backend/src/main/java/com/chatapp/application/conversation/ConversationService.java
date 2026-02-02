package com.chatapp.application.conversation;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.chatapp.domain.entity.Conversation;
import com.chatapp.domain.entity.ConversationMember;
import com.chatapp.domain.entity.Message;
import com.chatapp.infrastructure.mapper.ConversationMapper;
import com.chatapp.infrastructure.mapper.ConversationMemberMapper;
import com.chatapp.infrastructure.mapper.MessageMapper;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import org.springframework.stereotype.Service;

@Service
public class ConversationService {
  private final ConversationMapper conversationMapper;
  private final ConversationMemberMapper conversationMemberMapper;
  private final MessageMapper messageMapper;

  public ConversationService(
      ConversationMapper conversationMapper,
      ConversationMemberMapper conversationMemberMapper,
      MessageMapper messageMapper) {
    this.conversationMapper = conversationMapper;
    this.conversationMemberMapper = conversationMemberMapper;
    this.messageMapper = messageMapper;
  }

  public Long createConversation(Integer type, Long ownerId, List<Long> memberIds) {
    if (type != null && type == 1 && memberIds != null && memberIds.size() == 1) {
      Long peerId = memberIds.get(0);
      Long existing = findDirectConversation(ownerId, peerId);
      if (existing != null) return existing;
    }
    Conversation conv = new Conversation();
    conv.setType(type);
    conv.setCreatedAt(LocalDateTime.now());
    conversationMapper.insert(conv);

    List<Long> allMembers = new ArrayList<>(memberIds);
    if (!allMembers.contains(ownerId)) {
      allMembers.add(ownerId);
    }

    for (Long uid : allMembers) {
      ConversationMember member = new ConversationMember();
      member.setConversationId(conv.getId());
      member.setUserId(uid);
      member.setRole(0);
      member.setJoinAt(LocalDateTime.now());
      conversationMemberMapper.insert(member);
    }
    return conv.getId();
  }

  public List<Conversation> listConversations(Long userId) {
    List<ConversationMember> members = conversationMemberMapper.selectList(
        new LambdaQueryWrapper<ConversationMember>().eq(ConversationMember::getUserId, userId));
    List<Long> ids = new ArrayList<>();
    for (ConversationMember m : members) {
      ids.add(m.getConversationId());
    }
    if (ids.isEmpty()) return new ArrayList<>();
    return conversationMapper.selectList(
        new LambdaQueryWrapper<Conversation>()
            .in(Conversation::getId, ids)
            .orderByDesc(Conversation::getLastMessageAt));
  }

  private Long findDirectConversation(Long userId, Long peerId) {
    List<ConversationMember> mine = conversationMemberMapper.selectList(
        new LambdaQueryWrapper<ConversationMember>().eq(ConversationMember::getUserId, userId));
    if (mine.isEmpty()) return null;
    List<Long> ids = new ArrayList<>();
    for (ConversationMember m : mine) {
      ids.add(m.getConversationId());
    }
    if (ids.isEmpty()) return null;
    List<ConversationMember> common = conversationMemberMapper.selectList(
        new LambdaQueryWrapper<ConversationMember>()
            .eq(ConversationMember::getUserId, peerId)
            .in(ConversationMember::getConversationId, ids));
    if (common.isEmpty()) return null;
    for (ConversationMember cm : common) {
      Conversation conv = conversationMapper.selectById(cm.getConversationId());
      if (conv != null && conv.getType() != null && conv.getType() == 1) {
        return conv.getId();
      }
    }
    return null;
  }

  public List<Message> listMessages(Long conversationId, Long userId, Long cursor, int limit) {
    ConversationMember member = conversationMemberMapper.selectOne(
        new LambdaQueryWrapper<ConversationMember>()
            .eq(ConversationMember::getConversationId, conversationId)
            .eq(ConversationMember::getUserId, userId));
    if (member == null) return new ArrayList<>();
    LambdaQueryWrapper<Message> qw = new LambdaQueryWrapper<Message>()
        .eq(Message::getConversationId, conversationId)
        .orderByDesc(Message::getSeq)
        .last("limit " + limit);
    if (cursor != null && cursor > 0) {
      qw.lt(Message::getSeq, cursor);
    }
    return messageMapper.selectList(qw);
  }

  public List<Message> syncMessages(Long conversationId, Long userId, Long lastSeq, int limit) {
    ConversationMember member = conversationMemberMapper.selectOne(
        new LambdaQueryWrapper<ConversationMember>()
            .eq(ConversationMember::getConversationId, conversationId)
            .eq(ConversationMember::getUserId, userId));
    if (member == null) return new ArrayList<>();
    LambdaQueryWrapper<Message> qw = new LambdaQueryWrapper<Message>()
        .eq(Message::getConversationId, conversationId)
        .gt(Message::getSeq, lastSeq)
        .orderByAsc(Message::getSeq)
        .last("limit " + limit);
    return messageMapper.selectList(qw);
  }
}
