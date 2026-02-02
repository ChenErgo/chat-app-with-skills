package com.chatapp.infrastructure.ws;

import com.chatapp.application.messaging.MessagingService;
import com.chatapp.application.messaging.SendResult;
import com.chatapp.application.notification.PushService;
import com.chatapp.common.security.JwtUtil;
import com.chatapp.common.ws.WsEnvelope;
import com.chatapp.common.ws.WsResponse;
import com.chatapp.domain.entity.ConversationMember;
import com.chatapp.domain.entity.Conversation;
import com.chatapp.domain.entity.Message;
import com.fasterxml.jackson.databind.ObjectMapper;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import java.util.HashMap;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import com.chatapp.infrastructure.mapper.ConversationMapper;
import org.springframework.stereotype.Component;
import org.springframework.web.socket.TextMessage;
import org.springframework.web.socket.WebSocketSession;
import org.springframework.web.socket.handler.TextWebSocketHandler;

@Component
public class ChatWebSocketHandler extends TextWebSocketHandler {
  private final ObjectMapper objectMapper = new ObjectMapper();
  private final JwtUtil jwtUtil;
  private final MessagingService messagingService;
  private final PushService pushService;
  private final ConversationMapper conversationMapper;
  private final WsSessionRegistry sessionRegistry;

  public ChatWebSocketHandler(
      JwtUtil jwtUtil,
      MessagingService messagingService,
      PushService pushService,
      WsSessionRegistry sessionRegistry,
      ConversationMapper conversationMapper) {
    this.jwtUtil = jwtUtil;
    this.messagingService = messagingService;
    this.pushService = pushService;
    this.sessionRegistry = sessionRegistry;
    this.conversationMapper = conversationMapper;
  }

  @Override
  protected void handleTextMessage(WebSocketSession session, TextMessage message) throws Exception {
    WsEnvelope env = objectMapper.readValue(message.getPayload(), WsEnvelope.class);
    if (env.getType() == null) return;

    switch (env.getType()) {
      case "auth" -> handleAuth(session, env);
      case "ping" -> handlePing(session, env);
      case "msg_send" -> handleMsgSend(session, env);
      case "msg_read" -> handleMsgRead(session, env);
      case "msg_delivered" -> handleMsgDelivered(session, env);
      default -> sendError(session, env.getReqId(), "MSG_000", "Unknown event");
    }
  }

  @Override
  public void afterConnectionClosed(WebSocketSession session, org.springframework.web.socket.CloseStatus status) {
    Object uidObj = session.getAttributes().get("uid");
    if (uidObj instanceof Long uid) {
      sessionRegistry.remove(uid, session);
    }
  }

  private void handleAuth(WebSocketSession session, WsEnvelope env) throws Exception {
    String token = env.getPayload().path("access_token").asText(null);
    if (token == null) {
      sendError(session, env.getReqId(), "AUTH_401", "Missing token");
      return;
    }
    Claims claims;
    try {
      claims = jwtUtil.parse(token);
    } catch (JwtException ex) {
      sendError(session, env.getReqId(), "AUTH_401", "Token expired or invalid");
      return;
    }
    Object uidObj = claims.get("uid");
    if (!(uidObj instanceof Number)) {
      sendError(session, env.getReqId(), "AUTH_401", "Invalid token");
      return;
    }
    Long userId = ((Number) uidObj).longValue();
    session.getAttributes().put("uid", userId);
    sessionRegistry.add(userId, session);
    WsResponse res = new WsResponse("auth", env.getReqId(), System.currentTimeMillis());
    res.put("ok", true);
    session.sendMessage(new TextMessage(objectMapper.writeValueAsString(res)));
  }

  private void handlePing(WebSocketSession session, WsEnvelope env) throws Exception {
    WsResponse res = new WsResponse("pong", env.getReqId(), System.currentTimeMillis());
    session.sendMessage(new TextMessage(objectMapper.writeValueAsString(res)));
  }

  private void handleMsgSend(WebSocketSession session, WsEnvelope env) throws Exception {
    Object uidObj = session.getAttributes().get("uid");
    if (uidObj == null) {
      sendError(session, env.getReqId(), "AUTH_401", "Not authenticated");
      return;
    }
    Long senderId = (Long) uidObj;
    Long conversationId = env.getPayload().path("conversation_id").asLong();
    String clientMsgId = env.getPayload().path("client_msg_id").asText();
    Integer type = env.getPayload().path("type").asInt(1);
    String content = env.getPayload().path("content").asText(null);

    Message msg;
    boolean duplicate;
    try {
      SendResult result = messagingService.sendMessage(conversationId, senderId, clientMsgId, type, content);
      msg = result.getMessage();
      duplicate = result.isDuplicate();
    } catch (Exception ex) {
      sendError(session, env.getReqId(), "MSG_500", ex.getMessage());
      return;
    }

    WsResponse ack = new WsResponse("msg_ack", env.getReqId(), System.currentTimeMillis());
    ack.put("client_msg_id", clientMsgId)
        .put("msg_id", msg.getId())
        .put("seq", msg.getSeq())
        .put("created_at", msg.getCreatedAt() == null ? null : msg.getCreatedAt().toString());
    session.sendMessage(new TextMessage(objectMapper.writeValueAsString(ack)));

    if (duplicate) {
      return;
    }
    List<ConversationMember> members = messagingService.getMembers(conversationId);
    WsResponse deliver = new WsResponse("msg_deliver", null, System.currentTimeMillis());
    deliver.put("conversation_id", conversationId)
        .put("msg_id", msg.getId())
        .put("seq", msg.getSeq())
        .put("sender_id", senderId)
        .put("type", msg.getType())
        .put("content", msg.getContent())
        .put("created_at", msg.getCreatedAt() == null ? null : msg.getCreatedAt().toString());
    String deliverText = objectMapper.writeValueAsString(deliver);
    List<Long> offline = new ArrayList<>();
    for (ConversationMember m : members) {
      if (m.getUserId().equals(senderId)) {
        sessionRegistry.sendToUserExcept(senderId, session, deliverText);
      } else {
        sessionRegistry.sendToUser(m.getUserId(), deliverText);
        if (!sessionRegistry.isOnline(m.getUserId())) {
          offline.add(m.getUserId());
        }
      }
    }

    if (!offline.isEmpty()) {
      Conversation conv = conversationMapper.selectById(conversationId);
      Long groupId = conv == null ? null : conv.getGroupId();
      String title = (conv != null && conv.getType() != null && conv.getType() == 2) ? "New group message" : "New message";
      Map<String, String> data = new HashMap<>();
      data.put("type", "chat");
      data.put("conversation_id", conversationId.toString());
      data.put("message_id", msg.getId().toString());
      data.put("title", title);
      if (groupId != null) {
        data.put("group_id", groupId.toString());
      }
      pushService.pushToUsers(
          offline,
          title,
          msg.getContent() == null ? "" : msg.getContent(),
          data);
    }
  }

  private void handleMsgRead(WebSocketSession session, WsEnvelope env) throws Exception {
    Object uidObj = session.getAttributes().get("uid");
    if (uidObj == null) {
      sendError(session, env.getReqId(), "AUTH_401", "Not authenticated");
      return;
    }
    Long userId = (Long) uidObj;
    Long conversationId = env.getPayload().path("conversation_id").asLong();
    Long lastSeq = env.getPayload().path("last_seq").asLong();
    messagingService.markRead(conversationId, userId, lastSeq);

    WsResponse res = new WsResponse("msg_read", env.getReqId(), System.currentTimeMillis());
    res.put("conversation_id", conversationId).put("user_id", userId).put("last_seq", lastSeq);
    String text = objectMapper.writeValueAsString(res);
    for (var m : messagingService.getMembers(conversationId)) {
      if (m.getUserId().equals(userId)) continue;
      sessionRegistry.sendToUser(m.getUserId(), text);
    }
  }

  private void handleMsgDelivered(WebSocketSession session, WsEnvelope env) throws Exception {
    Object uidObj = session.getAttributes().get("uid");
    if (uidObj == null) {
      sendError(session, env.getReqId(), "AUTH_401", "Not authenticated");
      return;
    }
    Long userId = (Long) uidObj;
    Long conversationId = env.getPayload().path("conversation_id").asLong();
    Long messageId = env.getPayload().path("message_id").asLong();
    var msg = messagingService.markDelivered(conversationId, messageId, userId);

    WsResponse res = new WsResponse("msg_delivered", env.getReqId(), System.currentTimeMillis());
    res.put("conversation_id", conversationId)
        .put("message_id", messageId)
        .put("user_id", userId);

    String text = objectMapper.writeValueAsString(res);
    sessionRegistry.sendToUser(msg.getSenderId(), text);
  }

  private void sendError(WebSocketSession session, String reqId, String code, String message) throws Exception {
    WsResponse err = new WsResponse("error", reqId, System.currentTimeMillis());
    err.put("code", code).put("message", message);
    session.sendMessage(new TextMessage(objectMapper.writeValueAsString(err)));
  }
}
