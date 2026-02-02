package com.chatapp.application.group;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.chatapp.common.error.ErrorCode;
import com.chatapp.common.exception.BusinessException;
import com.chatapp.domain.entity.Conversation;
import com.chatapp.domain.entity.ConversationMember;
import com.chatapp.domain.entity.Group;
import com.chatapp.domain.entity.GroupMember;
import com.chatapp.infrastructure.mapper.ConversationMapper;
import com.chatapp.infrastructure.mapper.ConversationMemberMapper;
import com.chatapp.infrastructure.mapper.GroupMapper;
import com.chatapp.infrastructure.mapper.GroupMemberMapper;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import org.springframework.stereotype.Service;

@Service
public class GroupService {
  private final GroupMapper groupMapper;
  private final GroupMemberMapper groupMemberMapper;
  private final ConversationMapper conversationMapper;
  private final ConversationMemberMapper conversationMemberMapper;

  public GroupService(
      GroupMapper groupMapper,
      GroupMemberMapper groupMemberMapper,
      ConversationMapper conversationMapper,
      ConversationMemberMapper conversationMemberMapper) {
    this.groupMapper = groupMapper;
    this.groupMemberMapper = groupMemberMapper;
    this.conversationMapper = conversationMapper;
    this.conversationMemberMapper = conversationMemberMapper;
  }

  public Long createGroup(Long ownerId, String name, Long avatarMediaId, List<Long> memberIds) {
    Group group = new Group();
    group.setOwnerId(ownerId);
    group.setName(name);
    group.setAvatarMediaId(avatarMediaId);
    group.setCreatedAt(LocalDateTime.now());
    groupMapper.insert(group);

    Conversation conv = new Conversation();
    conv.setType(2);
    conv.setGroupId(group.getId());
    conv.setCreatedAt(LocalDateTime.now());
    conversationMapper.insert(conv);

    List<Long> allMembers = new ArrayList<>(memberIds);
    if (!allMembers.contains(ownerId)) {
      allMembers.add(ownerId);
    }

    for (Long uid : allMembers) {
      GroupMember gm = new GroupMember();
      gm.setGroupId(group.getId());
      gm.setUserId(uid);
      gm.setRole(uid.equals(ownerId) ? 1 : 0);
      gm.setJoinAt(LocalDateTime.now());
      groupMemberMapper.insert(gm);

      ConversationMember cm = new ConversationMember();
      cm.setConversationId(conv.getId());
      cm.setUserId(uid);
      cm.setRole(uid.equals(ownerId) ? 1 : 0);
      cm.setJoinAt(LocalDateTime.now());
      conversationMemberMapper.insert(cm);
    }

    return group.getId();
  }

  public void updateGroup(Long groupId, Long operatorId, String name, Long avatarMediaId, String notice) {
    Group group = groupMapper.selectById(groupId);
    if (group == null) {
      throw new BusinessException(ErrorCode.NOT_FOUND);
    }
    if (!group.getOwnerId().equals(operatorId)) {
      throw new BusinessException(ErrorCode.FORBIDDEN);
    }
    if (name != null) group.setName(name);
    if (avatarMediaId != null) group.setAvatarMediaId(avatarMediaId);
    if (notice != null) group.setNotice(notice);
    groupMapper.updateById(group);
  }

  public void addMembers(Long groupId, Long operatorId, List<Long> userIds) {
    Group group = groupMapper.selectById(groupId);
    if (group == null) throw new BusinessException(ErrorCode.NOT_FOUND);
    if (!group.getOwnerId().equals(operatorId)) throw new BusinessException(ErrorCode.FORBIDDEN);

    Long convId = getConversationIdByGroupId(groupId);
    for (Long uid : userIds) {
      GroupMember exist = groupMemberMapper.selectOne(
          new LambdaQueryWrapper<GroupMember>().eq(GroupMember::getGroupId, groupId).eq(GroupMember::getUserId, uid));
      if (exist == null) {
        GroupMember gm = new GroupMember();
        gm.setGroupId(groupId);
        gm.setUserId(uid);
        gm.setRole(0);
        gm.setJoinAt(LocalDateTime.now());
        groupMemberMapper.insert(gm);
      }

      ConversationMember cm = conversationMemberMapper.selectOne(
          new LambdaQueryWrapper<ConversationMember>()
              .eq(ConversationMember::getConversationId, convId)
              .eq(ConversationMember::getUserId, uid));
      if (cm == null) {
        ConversationMember newCm = new ConversationMember();
        newCm.setConversationId(convId);
        newCm.setUserId(uid);
        newCm.setRole(0);
        newCm.setJoinAt(LocalDateTime.now());
        conversationMemberMapper.insert(newCm);
      }
    }
  }

  public void removeMember(Long groupId, Long operatorId, Long userId) {
    Group group = groupMapper.selectById(groupId);
    if (group == null) throw new BusinessException(ErrorCode.NOT_FOUND);
    if (!group.getOwnerId().equals(operatorId)) throw new BusinessException(ErrorCode.FORBIDDEN);

    groupMemberMapper.delete(
        new LambdaQueryWrapper<GroupMember>().eq(GroupMember::getGroupId, groupId).eq(GroupMember::getUserId, userId));

    conversationMemberMapper.delete(
        new LambdaQueryWrapper<ConversationMember>()
            .eq(ConversationMember::getConversationId, getConversationIdByGroupId(groupId))
            .eq(ConversationMember::getUserId, userId));
  }

  public List<GroupMember> listMembers(Long groupId) {
    return groupMemberMapper.selectList(
        new LambdaQueryWrapper<GroupMember>().eq(GroupMember::getGroupId, groupId));
  }

  public Group getGroup(Long groupId) {
    return groupMapper.selectById(groupId);
  }

  private Long getConversationIdByGroupId(Long groupId) {
    Conversation conv = conversationMapper.selectOne(
        new LambdaQueryWrapper<Conversation>()
            .eq(Conversation::getGroupId, groupId)
            .eq(Conversation::getType, 2));
    if (conv == null) throw new BusinessException(ErrorCode.NOT_FOUND);
    return conv.getId();
  }
}
