package com.chatapp.common.filter;

import com.chatapp.common.context.AuthContext;
import com.chatapp.common.security.JwtUtil;
import io.jsonwebtoken.Claims;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

@Component
public class AuthFilter extends OncePerRequestFilter {
  private final JwtUtil jwtUtil;

  public AuthFilter(JwtUtil jwtUtil) {
    this.jwtUtil = jwtUtil;
  }

  @Override
  protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
      throws ServletException, IOException {
    String auth = request.getHeader("Authorization");
    if (auth != null && auth.startsWith("Bearer ")) {
      String token = auth.substring(7).trim();
      try {
        Claims claims = jwtUtil.parse(token);
        Object uid = claims.get("uid");
        Object did = claims.get("did");
        if (uid instanceof Number) {
          Long userId = ((Number) uid).longValue();
          String deviceId = did == null ? null : did.toString();
          AuthContext.set(userId, deviceId);
        }
      } catch (Exception ignored) {
        // ignore invalid token
      }
    }
    try {
      filterChain.doFilter(request, response);
    } finally {
      AuthContext.clear();
    }
  }
}
