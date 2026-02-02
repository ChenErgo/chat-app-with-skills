package com.chatapp.api.conversation;

import com.chatapp.api.conversation.dto.ConversationDto;
import com.chatapp.api.conversation.dto.CreateConversationRequest;
import com.chatapp.api.conversation.dto.MessageDto;
import com.chatapp.api.conversation.dto.MessagePage;
import com.chatapp.api.conversation.dto.SyncRequest;
import com.chatapp.api.conversation.dto.SyncResponse;
import com.chatapp.application.conversation.ConversationService;
import com.chatapp.common.api.ApiResponse;
import com.chatapp.common.context.AuthContext;
import com.chatapp.domain.entity.Conversation;
import com.chatapp.domain.entity.ConversationMember;
import com.chatapp.domain.entity.Message;
import com.chatapp.infrastructure.mapper.ConversationMemberMapper;
import com.chatapp.infrastructure.mapper.MessageMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import jakarta.validation.Valid;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/conversations")
public class ConversationController {
  private final ConversationService conversationService;
  private final ConversationMemberMapper conversationMemberMapper;
  private final MessageMapper messageMapper;

  public ConversationController(
      ConversationService conversationService,
      ConversationMemberMapper conversationMemberMapper,
      MessageMapper messageMapper) {
    this.conversationService = conversationService;
    this.conversationMemberMapper = conversationMemberMapper;
    this.messageMapper = messageMapper;
  }

  @GetMapping
  public ApiResponse<List<ConversationDto>> list() {
    Long userId = AuthContext.requireUserId();
    List<Conversation> conversations = conversationService.listConversations(userId);
    DateTimeFormatter fmt = DateTimeFormatter.ISO_LOCAL_DATE_TIME;
    List<ConversationDto> res = new ArrayList<>();
    for (Conversation c : conversations) {
      String lastAt = c.getLastMessageAt() == null ? null : c.getLastMessageAt().format(fmt);
      ConversationDto dto = new ConversationDto(c.getId(), c.getType(), c.getLastMessageId(), lastAt);
      dto.setGroupId(c.getGroupId());
      if (c.getLastMessageId() != null) {
        Message lastMsg = messageMapper.selectById(c.getLastMessageId());
        if (lastMsg != null) {
          dto.setLastMessageText(lastMsg.getType() != null && lastMsg.getType() == 2 ? "[Image]" : lastMsg.getContent());
        }
      }
      ConversationMember member = conversationMemberMapper.selectOne(
          new LambdaQueryWrapper<ConversationMember>()
              .eq(ConversationMember::getConversationId, c.getId())
              .eq(ConversationMember::getUserId, userId));
      if (member != null) {
        Long lastRead = member.getLastReadSeq() == null ? 0L : member.getLastReadSeq();
        Long unread = messageMapper.selectCount(
            new LambdaQueryWrapper<Message>()
                .eq(Message::getConversationId, c.getId())
                .gt(Message::getSeq, lastRead));
        dto.setUnread(unread == null ? 0 : unread.intValue());
      } else {
        dto.setUnread(0);
      }
      res.add(dto);
    }
    return ApiResponse.ok(res);
  }

  @PostMapping
  public ApiResponse<Long> create(@Valid @RequestBody CreateConversationRequest req) {
    Long userId = AuthContext.requireUserId();
    Long convId = conversationService.createConversation(req.getType(), userId, req.getMemberIds());
    return ApiResponse.ok(convId);
  }

  @GetMapping("/{id}/messages")
  public ApiResponse<MessagePage> messages(
      @PathVariable("id") Long conversationId,
      @RequestParam(value = "cursor", required = false) Long cursor,
      @RequestParam(value = "limit", defaultValue = "20") int limit) {
    Long userId = AuthContext.requireUserId();
    List<Message> list = conversationService.listMessages(conversationId, userId, cursor, limit);
    if (list.isEmpty()) {
      return ApiResponse.ok(new MessagePage(Collections.emptyList(), null));
    }
    DateTimeFormatter fmt = DateTimeFormatter.ISO_LOCAL_DATE_TIME;
    List<MessageDto> items = new ArrayList<>();
    for (Message m : list) {
      MessageDto dto = new MessageDto();
      dto.setId(m.getId());
      dto.setConversationId(m.getConversationId());
      dto.setSenderId(m.getSenderId());
      dto.setType(m.getType());
      dto.setContent(m.getContent());
      dto.setSeq(m.getSeq());
      dto.setStatus(m.getStatus());
      dto.setRecallAt(m.getRecallAt() == null ? null : m.getRecallAt().format(fmt));
      dto.setCreatedAt(m.getCreatedAt() == null ? null : m.getCreatedAt().format(fmt));
      items.add(dto);
    }
    Long nextCursor = items.get(items.size() - 1).getSeq();
    return ApiResponse.ok(new MessagePage(items, nextCursor));
  }

  @PostMapping("/{id}/sync")
  public ApiResponse<SyncResponse> sync(
      @PathVariable("id") Long conversationId,
      @Valid @RequestBody SyncRequest req,
      @RequestParam(value = "limit", defaultValue = "50") int limit) {
    Long userId = AuthContext.requireUserId();
    List<Message> list = conversationService.syncMessages(conversationId, userId, req.getLastSeq(), limit);
    List<MessageDto> items = new ArrayList<>();
    DateTimeFormatter fmt = DateTimeFormatter.ISO_LOCAL_DATE_TIME;
    for (Message m : list) {
      MessageDto dto = new MessageDto();
      dto.setId(m.getId());
      dto.setConversationId(m.getConversationId());
      dto.setSenderId(m.getSenderId());
      dto.setType(m.getType());
      dto.setContent(m.getContent());
      dto.setSeq(m.getSeq());
      dto.setStatus(m.getStatus());
      dto.setRecallAt(m.getRecallAt() == null ? null : m.getRecallAt().format(fmt));
      dto.setCreatedAt(m.getCreatedAt() == null ? null : m.getCreatedAt().format(fmt));
      items.add(dto);
    }
    Long nextSeq = items.isEmpty() ? req.getLastSeq() : items.get(items.size() - 1).getSeq();
    return ApiResponse.ok(new SyncResponse(conversationId, items, nextSeq));
  }
}
