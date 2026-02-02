package com.chatapp.api.conversation;

import com.chatapp.api.conversation.dto.ReadReceiptRequest;
import com.chatapp.api.conversation.dto.RecallRequest;
import com.chatapp.api.conversation.dto.DeliveredRequest;
import com.chatapp.application.messaging.MessagingService;
import com.chatapp.common.api.ApiResponse;
import com.chatapp.common.context.AuthContext;
import com.chatapp.common.ws.WsResponse;
import com.chatapp.domain.entity.Message;
import com.chatapp.infrastructure.ws.WsSessionRegistry;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.validation.Valid;
import java.util.HashMap;
import java.util.Map;
import java.time.format.DateTimeFormatter;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/conversations")
public class MessageActionController {
  private final MessagingService messagingService;
  private final WsSessionRegistry sessionRegistry;
  private final ObjectMapper objectMapper = new ObjectMapper();

  public MessageActionController(MessagingService messagingService, WsSessionRegistry sessionRegistry) {
    this.messagingService = messagingService;
    this.sessionRegistry = sessionRegistry;
  }

  @PostMapping("/{id}/read")
  public ApiResponse<Map<String, Object>> read(
      @PathVariable("id") Long conversationId,
      @Valid @RequestBody ReadReceiptRequest req) {
    Long userId = AuthContext.requireUserId();
    messagingService.markRead(conversationId, userId, req.getLastSeq());
    Map<String, Object> res = new HashMap<>();
    res.put("ok", true);
    return ApiResponse.ok(res);
  }

  @PostMapping("/{id}/recall")
  public ApiResponse<Map<String, Object>> recall(
      @PathVariable("id") Long conversationId,
      @Valid @RequestBody RecallRequest req) {
    Long userId = AuthContext.requireUserId();
    Message msg = messagingService.recallMessage(req.getMessageId(), userId);
    WsResponse res = new WsResponse("msg_recall", null, System.currentTimeMillis());
    res.put("conversation_id", conversationId).put("msg_id", msg.getId());
    if (msg.getRecallAt() != null) {
      res.put("recall_at", msg.getRecallAt().format(DateTimeFormatter.ISO_LOCAL_DATE_TIME));
    }
    try {
      String text = objectMapper.writeValueAsString(res);
      for (var m : messagingService.getMembers(conversationId)) {
        sessionRegistry.sendToUser(m.getUserId(), text);
      }
    } catch (Exception ignored) {}
    Map<String, Object> resMap = new HashMap<>();
    resMap.put("ok", true);
    return ApiResponse.ok(resMap);
  }

  @PostMapping("/{id}/delivered")
  public ApiResponse<Map<String, Object>> delivered(
      @PathVariable("id") Long conversationId,
      @Valid @RequestBody DeliveredRequest req) {
    Long userId = AuthContext.requireUserId();
    messagingService.markDelivered(conversationId, req.getMessageId(), userId);
    Map<String, Object> res = new HashMap<>();
    res.put("ok", true);
    return ApiResponse.ok(res);
  }
}
