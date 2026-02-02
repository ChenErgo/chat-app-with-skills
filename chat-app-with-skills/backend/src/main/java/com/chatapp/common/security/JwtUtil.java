package com.chatapp.common.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import io.jsonwebtoken.security.Keys;
import java.nio.charset.StandardCharsets;
import java.security.Key;
import java.time.Instant;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

@Component
public class JwtUtil {
  @Value("${app.jwt.secret}")
  private String secret;

  @Value("${app.jwt.access-ttl-minutes}")
  private long accessTtlMinutes;

  @Value("${app.jwt.refresh-ttl-days}")
  private long refreshTtlDays;

  public String generateAccessToken(Long userId, String deviceId) {
    return generateToken(userId, deviceId, accessTtlMinutes * 60, "access");
  }

  public String generateRefreshToken(Long userId, String deviceId) {
    return generateToken(userId, deviceId, refreshTtlDays * 24 * 3600, "refresh");
  }

  public Claims parse(String token) {
    return Jwts.parserBuilder().setSigningKey(key()).build().parseClaimsJws(token).getBody();
  }

  private String generateToken(Long userId, String deviceId, long ttlSeconds, String type) {
    Instant now = Instant.now();
    Map<String, Object> claims = new HashMap<>();
    claims.put("uid", userId);
    claims.put("did", deviceId);
    claims.put("typ", type);
    return Jwts.builder()
        .setClaims(claims)
        .setSubject(String.valueOf(userId))
        .setIssuedAt(Date.from(now))
        .setExpiration(Date.from(now.plusSeconds(ttlSeconds)))
        .signWith(key(), SignatureAlgorithm.HS256)
        .compact();
  }

  private Key key() {
    return Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
  }
}
