package com.chatapp.infrastructure.ws;

import java.io.IOException;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import org.springframework.stereotype.Component;
import org.springframework.web.socket.TextMessage;
import org.springframework.web.socket.WebSocketSession;

@Component
public class WsSessionRegistry {
  private final ConcurrentHashMap<Long, Set<WebSocketSession>> sessions = new ConcurrentHashMap<>();

  public void add(Long userId, WebSocketSession session) {
    sessions.computeIfAbsent(userId, k -> ConcurrentHashMap.newKeySet()).add(session);
  }

  public void remove(Long userId, WebSocketSession session) {
    Set<WebSocketSession> set = sessions.get(userId);
    if (set != null) {
      set.remove(session);
      if (set.isEmpty()) {
        sessions.remove(userId);
      }
    }
  }

  public void sendToUser(Long userId, String text) {
    Set<WebSocketSession> set = sessions.get(userId);
    if (set == null) return;
    for (WebSocketSession s : set) {
      try {
        if (s.isOpen()) {
          s.sendMessage(new TextMessage(text));
        }
      } catch (IOException ignored) {
        // ignore send failure
      }
    }
  }

  public boolean isOnline(Long userId) {
    Set<WebSocketSession> set = sessions.get(userId);
    if (set == null || set.isEmpty()) return false;
    for (WebSocketSession s : set) {
      if (s.isOpen()) return true;
    }
    return false;
  }

  public void sendToUserExcept(Long userId, WebSocketSession exclude, String text) {
    Set<WebSocketSession> set = sessions.get(userId);
    if (set == null) return;
    for (WebSocketSession s : set) {
      if (exclude != null && s.getId().equals(exclude.getId())) continue;
      try {
        if (s.isOpen()) {
          s.sendMessage(new TextMessage(text));
        }
      } catch (IOException ignored) {
        // ignore send failure
      }
    }
  }
}
