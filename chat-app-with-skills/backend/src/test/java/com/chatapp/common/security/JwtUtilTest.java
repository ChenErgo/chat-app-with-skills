package com.chatapp.common.security;

import io.jsonwebtoken.Claims;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

import static org.junit.jupiter.api.Assertions.*;

public class JwtUtilTest {

  @Test
  void generateAndParseAccessToken() {
    JwtUtil util = new JwtUtil();
    ReflectionTestUtils.setField(util, "secret", "0123456789abcdef0123456789abcdef");
    ReflectionTestUtils.setField(util, "accessTtlMinutes", 5L);
    ReflectionTestUtils.setField(util, "refreshTtlDays", 7L);

    String token = util.generateAccessToken(1001L, "device-1");
    assertNotNull(token);

    Claims claims = util.parse(token);
    assertEquals("1001", claims.getSubject());
    assertEquals(1001L, ((Number) claims.get("uid")).longValue());
    assertEquals("device-1", claims.get("did"));
    assertEquals("access", claims.get("typ"));
  }

  @Test
  void generateRefreshTokenHasCorrectType() {
    JwtUtil util = new JwtUtil();
    ReflectionTestUtils.setField(util, "secret", "0123456789abcdef0123456789abcdef");
    ReflectionTestUtils.setField(util, "accessTtlMinutes", 5L);
    ReflectionTestUtils.setField(util, "refreshTtlDays", 7L);

    String token = util.generateRefreshToken(2002L, "device-2");
    Claims claims = util.parse(token);
    assertEquals("refresh", claims.get("typ"));
  }
}
