package com.chatapp.application.messaging;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.chatapp.common.error.ErrorCode;
import com.chatapp.common.exception.BusinessException;
import com.chatapp.domain.entity.Conversation;
import com.chatapp.domain.entity.ConversationMember;
import com.chatapp.domain.entity.Message;
import com.chatapp.domain.entity.MessageReceipt;
import com.chatapp.infrastructure.mapper.ConversationMapper;
import com.chatapp.infrastructure.mapper.ConversationMemberMapper;
import com.chatapp.infrastructure.mapper.MessageMapper;
import com.chatapp.infrastructure.mapper.MessageReceiptMapper;
import java.time.LocalDateTime;
import java.util.List;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Service;
import org.springframework.beans.factory.annotation.Value;

@Service
public class MessagingService {
  private final MessageMapper messageMapper;
  private final ConversationMapper conversationMapper;
  private final ConversationMemberMapper conversationMemberMapper;
  private final StringRedisTemplate redisTemplate;
  private final MessageReceiptMapper messageReceiptMapper;

  @Value("${app.messaging.recall-window-minutes}")
  private long recallWindowMinutes;

  public MessagingService(
      MessageMapper messageMapper,
      ConversationMapper conversationMapper,
      ConversationMemberMapper conversationMemberMapper,
      StringRedisTemplate redisTemplate,
      MessageReceiptMapper messageReceiptMapper) {
    this.messageMapper = messageMapper;
    this.conversationMapper = conversationMapper;
    this.conversationMemberMapper = conversationMemberMapper;
    this.redisTemplate = redisTemplate;
    this.messageReceiptMapper = messageReceiptMapper;
  }

  public SendResult sendMessage(Long conversationId, Long senderId, String clientMsgId, Integer type, String content) {
    Conversation conv = conversationMapper.selectById(conversationId);
    if (conv == null) {
      throw new BusinessException(ErrorCode.MSG_CONVERSATION_NOT_FOUND);
    }
    ConversationMember member = conversationMemberMapper.selectOne(
        new LambdaQueryWrapper<ConversationMember>()
            .eq(ConversationMember::getConversationId, conversationId)
            .eq(ConversationMember::getUserId, senderId));
    if (member == null) {
      throw new BusinessException(ErrorCode.MSG_NOT_MEMBER);
    }
    Message existing = messageMapper.selectOne(
        new LambdaQueryWrapper<Message>()
            .eq(Message::getSenderId, senderId)
            .eq(Message::getClientMsgId, clientMsgId));
    if (existing != null) {
      if (!existing.getConversationId().equals(conversationId)) {
        throw new BusinessException(ErrorCode.BAD_REQUEST);
      }
      return new SendResult(existing, true);
    }

    Long seq = nextSeq(conversationId);

    Message message = new Message();
    message.setConversationId(conversationId);
    message.setSenderId(senderId);
    message.setClientMsgId(clientMsgId);
    message.setType(type);
    message.setContent(content);
    message.setSeq(seq);
    message.setStatus(0);
    message.setCreatedAt(LocalDateTime.now());
    messageMapper.insert(message);
    conv.setLastMessageId(message.getId());
    conv.setLastMessageAt(message.getCreatedAt());
    conversationMapper.updateById(conv);
    return new SendResult(message, false);
  }

  public List<ConversationMember> getMembers(Long conversationId) {
    return conversationMemberMapper.selectList(
        new LambdaQueryWrapper<ConversationMember>().eq(ConversationMember::getConversationId, conversationId));
  }

  public void markRead(Long conversationId, Long userId, Long lastSeq) {
    ConversationMember member = conversationMemberMapper.selectOne(
        new LambdaQueryWrapper<ConversationMember>()
            .eq(ConversationMember::getConversationId, conversationId)
            .eq(ConversationMember::getUserId, userId));
    if (member == null) {
      throw new BusinessException(ErrorCode.MSG_NOT_MEMBER);
    }
    member.setLastReadSeq(lastSeq);
    conversationMemberMapper.updateById(member);
  }

  public Message markDelivered(Long conversationId, Long messageId, Long userId) {
    ConversationMember member = conversationMemberMapper.selectOne(
        new LambdaQueryWrapper<ConversationMember>()
            .eq(ConversationMember::getConversationId, conversationId)
            .eq(ConversationMember::getUserId, userId));
    if (member == null) {
      throw new BusinessException(ErrorCode.MSG_NOT_MEMBER);
    }
    Message msg = messageMapper.selectById(messageId);
    if (msg == null) {
      throw new BusinessException(ErrorCode.NOT_FOUND);
    }
    if (!msg.getConversationId().equals(conversationId)) {
      throw new BusinessException(ErrorCode.BAD_REQUEST);
    }
    MessageReceipt receipt = messageReceiptMapper.selectOne(
        new LambdaQueryWrapper<MessageReceipt>()
            .eq(MessageReceipt::getMessageId, messageId)
            .eq(MessageReceipt::getUserId, userId));
    if (receipt == null) {
      receipt = new MessageReceipt();
      receipt.setMessageId(messageId);
      receipt.setUserId(userId);
      receipt.setDeliveredAt(LocalDateTime.now());
      messageReceiptMapper.insert(receipt);
    } else if (receipt.getDeliveredAt() == null) {
      receipt.setDeliveredAt(LocalDateTime.now());
      messageReceiptMapper.updateById(receipt);
    }
    return msg;
  }

  public Message recallMessage(Long messageId, Long userId) {
    Message msg = messageMapper.selectById(messageId);
    if (msg == null) {
      throw new BusinessException(ErrorCode.NOT_FOUND);
    }
    if (!msg.getSenderId().equals(userId)) {
      throw new BusinessException(ErrorCode.FORBIDDEN);
    }
    if (msg.getCreatedAt() == null) {
      throw new BusinessException(ErrorCode.MSG_RECALL_EXPIRED);
    }
    LocalDateTime deadline = msg.getCreatedAt().plusMinutes(recallWindowMinutes);
    if (LocalDateTime.now().isAfter(deadline)) {
      throw new BusinessException(ErrorCode.MSG_RECALL_EXPIRED);
    }
    msg.setStatus(2); // recalled
    msg.setRecallAt(LocalDateTime.now());
    messageMapper.updateById(msg);
    return msg;
  }

  private Long nextSeq(Long conversationId) {
    Long seq = redisTemplate.opsForValue().increment("msgseq:" + conversationId);
    return seq == null ? 1L : seq;
  }
}
