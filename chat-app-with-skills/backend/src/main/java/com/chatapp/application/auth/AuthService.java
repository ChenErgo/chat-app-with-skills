package com.chatapp.application.auth;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.chatapp.api.auth.dto.LoginPasswordRequest;
import com.chatapp.api.auth.dto.RefreshTokenRequest;
import com.chatapp.api.auth.dto.RegisterRequest;
import com.chatapp.api.auth.dto.TokenResponse;
import com.chatapp.api.auth.dto.VerifyOtpRequest;
import com.chatapp.common.context.AuthContext;
import com.chatapp.common.error.ErrorCode;
import com.chatapp.common.exception.BusinessException;
import com.chatapp.common.security.JwtUtil;
import com.chatapp.domain.entity.User;
import com.chatapp.domain.entity.UserDevice;
import com.chatapp.domain.entity.UserProfile;
import com.chatapp.domain.entity.UserSession;
import com.chatapp.infrastructure.mapper.UserDeviceMapper;
import com.chatapp.infrastructure.mapper.UserMapper;
import com.chatapp.infrastructure.mapper.UserProfileMapper;
import com.chatapp.infrastructure.mapper.UserSessionMapper;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.HexFormat;
import java.util.Random;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
public class AuthService {
  private static final Logger log = LoggerFactory.getLogger(AuthService.class);
  private static final String OTP_KEY_PREFIX = "otp:";
  private static final String OTP_SEND_PREFIX = "otp:send:";
  private static final String OTP_VERIFY_PREFIX = "otp:verify:";
  private static final String LOGIN_FAIL_PREFIX = "login:fail:";

  private final UserMapper userMapper;
  private final UserProfileMapper userProfileMapper;
  private final UserDeviceMapper userDeviceMapper;
  private final UserSessionMapper userSessionMapper;
  private final StringRedisTemplate redisTemplate;
  private final PasswordEncoder passwordEncoder;
  private final JwtUtil jwtUtil;

  @Value("${app.jwt.access-ttl-minutes}")
  private long accessTtlMinutes;

  @Value("${app.jwt.refresh-ttl-days}")
  private long refreshTtlDays;
  @Value("${app.auth.otp.send-limit-per-hour:5}")
  private int otpSendLimitPerHour;
  @Value("${app.auth.otp.verify-limit-per-10min:10}")
  private int otpVerifyLimitPer10Min;
  @Value("${app.auth.login.fail-limit-per-10min:10}")
  private int loginFailLimitPer10Min;
@Value("${app.auth.device-session-enabled:true}")
  private boolean deviceSessionEnabled;

  public AuthService(
      UserMapper userMapper,
      UserProfileMapper userProfileMapper,
      UserDeviceMapper userDeviceMapper,
      UserSessionMapper userSessionMapper,
      StringRedisTemplate redisTemplate,
      PasswordEncoder passwordEncoder,
      JwtUtil jwtUtil) {
    this.userMapper = userMapper;
    this.userProfileMapper = userProfileMapper;
    this.userDeviceMapper = userDeviceMapper;
    this.userSessionMapper = userSessionMapper;
    this.redisTemplate = redisTemplate;
    this.passwordEncoder = passwordEncoder;
    this.jwtUtil = jwtUtil;
  }

  public void sendOtp(String account) {
    checkRateLimit(OTP_SEND_PREFIX + account, otpSendLimitPerHour, Duration.ofHours(1));
    String code = String.format("%06d", new Random().nextInt(1_000_000));
    redisTemplate.opsForValue().set(otpKey(account), code, Duration.ofMinutes(5));
    // TODO: integrate SMS/Email provider
  }

  public TokenResponse register(RegisterRequest req) {
    verifyOtp(req.getAccount(), req.getOtpCode());
    if (findByAccount(req.getAccount()) != null) {
      throw new BusinessException("AUTH_010", "Account already exists");
    }
    User user = new User();
    user.setAccount(req.getAccount());
    setAccountFields(user, req.getAccount());
    user.setPasswordHash(passwordEncoder.encode(req.getPassword()));
    user.setStatus(1);
    userMapper.insert(user);

    UserProfile profile = new UserProfile();
    profile.setUserId(user.getId());
    userProfileMapper.insert(profile);

    return issueTokens(user.getId(), req.getDeviceId(), req.getPlatform());
  }

  public TokenResponse loginPassword(LoginPasswordRequest req) {
    log.info("auth loginPassword check rate limit account={}", req.getAccount());
    if (isRateLimited(LOGIN_FAIL_PREFIX + req.getAccount(), loginFailLimitPer10Min)) {
      throw new BusinessException(ErrorCode.AUTH_RATE_LIMITED);
    }
    log.info("auth loginPassword find user account={}", req.getAccount());
    User user = findByAccount(req.getAccount());
    if (user == null || user.getPasswordHash() == null) {
      incrementWithTtl(LOGIN_FAIL_PREFIX + req.getAccount(), Duration.ofMinutes(10));
      throw new BusinessException(ErrorCode.AUTH_INVALID_CREDENTIALS);
    }
    log.info("auth loginPassword verify password userId={}", user.getId());
    if (!passwordEncoder.matches(req.getPassword(), user.getPasswordHash())) {
      incrementWithTtl(LOGIN_FAIL_PREFIX + req.getAccount(), Duration.ofMinutes(10));
      throw new BusinessException(ErrorCode.AUTH_INVALID_CREDENTIALS);
    }
    redisTemplate.delete(LOGIN_FAIL_PREFIX + req.getAccount());
    log.info("auth loginPassword issue tokens userId={} deviceId={}", user.getId(), req.getDeviceId());
    return issueTokens(user.getId(), req.getDeviceId(), req.getPlatform());
  }

  public TokenResponse loginOtp(VerifyOtpRequest req) {
    verifyOtp(req.getAccount(), req.getOtpCode());
    redisTemplate.delete(OTP_VERIFY_PREFIX + req.getAccount());
    User user = findByAccount(req.getAccount());
    if (user == null) {
      user = new User();
      user.setAccount(req.getAccount());
      setAccountFields(user, req.getAccount());
      user.setStatus(1);
      userMapper.insert(user);

      UserProfile profile = new UserProfile();
      profile.setUserId(user.getId());
      userProfileMapper.insert(profile);
    }
    return issueTokens(user.getId(), req.getDeviceId(), req.getPlatform());
  }

  public TokenResponse refreshToken(RefreshTokenRequest req) {
    String refreshToken = req.getRefreshToken();
    String tokenHash = hashToken(refreshToken);
    Long userId;
    String deviceId;
    try {
      var claims = jwtUtil.parse(refreshToken);
      Object typ = claims.get("typ");
      if (typ == null || !"refresh".equals(typ.toString())) {
        throw new BusinessException(ErrorCode.UNAUTHORIZED);
      }
      Object uidObj = claims.get("uid");
      if (!(uidObj instanceof Number)) {
        throw new BusinessException(ErrorCode.UNAUTHORIZED);
      }
      userId = ((Number) uidObj).longValue();
      deviceId = claims.get("did", String.class);
    } catch (BusinessException ex) {
      throw ex;
    } catch (Exception ex) {
      throw new BusinessException(ErrorCode.UNAUTHORIZED);
    }

    if (deviceId == null || !deviceId.equals(req.getDeviceId())) {
      throw new BusinessException(ErrorCode.UNAUTHORIZED);
    }

    UserSession session = userSessionMapper.selectOne(
        new LambdaQueryWrapper<UserSession>()
            .eq(UserSession::getUserId, userId)
            .eq(UserSession::getDeviceId, req.getDeviceId())
            .eq(UserSession::getRefreshTokenHash, tokenHash));

    if (session == null || session.getRevokedAt() != null || session.getExpiresAt().isBefore(LocalDateTime.now())) {
      throw new BusinessException(ErrorCode.UNAUTHORIZED);
    }

    return issueTokens(userId, deviceId, null);
  }

  public void logout(String deviceId) {
    Long userId = AuthContext.requireUserId();
    UserSession session = userSessionMapper.selectOne(
        new LambdaQueryWrapper<UserSession>()
            .eq(UserSession::getUserId, userId)
            .eq(UserSession::getDeviceId, deviceId));
    if (session != null) {
      session.setRevokedAt(LocalDateTime.now());
      userSessionMapper.updateById(session);
    }
  }

  public void revokeDevice(Long userId, String deviceId) {
    UserSession session = userSessionMapper.selectOne(
        new LambdaQueryWrapper<UserSession>()
            .eq(UserSession::getUserId, userId)
            .eq(UserSession::getDeviceId, deviceId));
    if (session != null) {
      session.setRevokedAt(LocalDateTime.now());
      userSessionMapper.updateById(session);
    }
  }

  private void verifyOtp(String account, String otpCode) {
    checkRateLimit(OTP_VERIFY_PREFIX + account, otpVerifyLimitPer10Min, Duration.ofMinutes(10));
    String key = otpKey(account);
    String cached = redisTemplate.opsForValue().get(key);
    if (cached == null) {
      throw new BusinessException(ErrorCode.AUTH_OTP_EXPIRED);
    }
    if (!cached.equals(otpCode)) {
      throw new BusinessException(ErrorCode.AUTH_OTP_INVALID);
    }
    redisTemplate.delete(key);
  }

  private User findByAccount(String account) {
    LambdaQueryWrapper<User> qw = new LambdaQueryWrapper<>();
    qw.eq(User::getAccount, account)
        .or()
        .eq(User::getEmail, account)
        .or()
        .eq(User::getPhone, account);
    return userMapper.selectOne(qw);
  }

  private void setAccountFields(User user, String account) {
    if (account.contains("@")) {
      user.setEmail(account);
    } else {
      user.setPhone(account);
    }
  }

  private TokenResponse issueTokens(Long userId, String deviceId, String platform) {
    log.info("auth issueTokens start userId={} deviceId={}", userId, deviceId);
    String accessToken = jwtUtil.generateAccessToken(userId, deviceId);
    String refreshToken = jwtUtil.generateRefreshToken(userId, deviceId);

    if (deviceSessionEnabled) {
      log.info("auth issueTokens upsertDevice userId={}", userId);
      upsertDevice(userId, deviceId, platform);
      log.info("auth issueTokens upsertSession userId={}", userId);
      upsertSession(userId, deviceId, refreshToken);
    } else {
      log.warn("auth issueTokens device/session disabled, skip upsert for userId={}", userId);
    }

    log.info("auth issueTokens done userId={}", userId);
    return new TokenResponse(accessToken, refreshToken, accessTtlMinutes * 60);
  }

  private void upsertDevice(Long userId, String deviceId, String platform) {
    UserDevice device = userDeviceMapper.selectOne(
        new LambdaQueryWrapper<UserDevice>()
            .eq(UserDevice::getUserId, userId)
            .eq(UserDevice::getDeviceId, deviceId));
    if (device == null) {
      device = new UserDevice();
      device.setUserId(userId);
      device.setDeviceId(deviceId);
    }
    if (platform != null && !platform.isBlank()) {
      device.setPlatform(platform);
    }
    device.setLastSeen(LocalDateTime.now());
    if (device.getId() == null) {
      userDeviceMapper.insert(device);
    } else {
      userDeviceMapper.updateById(device);
    }
  }

  private void upsertSession(Long userId, String deviceId, String refreshToken) {
    UserSession session = userSessionMapper.selectOne(
        new LambdaQueryWrapper<UserSession>()
            .eq(UserSession::getUserId, userId)
            .eq(UserSession::getDeviceId, deviceId));
    if (session == null) {
      session = new UserSession();
      session.setUserId(userId);
      session.setDeviceId(deviceId);
    }
    session.setRefreshTokenHash(hashToken(refreshToken));
    session.setExpiresAt(LocalDateTime.now().plusDays(refreshTtlDays));
    session.setRevokedAt(null);
    if (session.getId() == null) {
      userSessionMapper.insert(session);
    } else {
      userSessionMapper.updateById(session);
    }
  }

  private String otpKey(String account) {
    return OTP_KEY_PREFIX + account;
  }

  private String hashToken(String token) {
    try {
      MessageDigest digest = MessageDigest.getInstance("SHA-256");
      byte[] hash = digest.digest(token.getBytes(StandardCharsets.UTF_8));
      return HexFormat.of().formatHex(hash);
    } catch (Exception e) {
      throw new IllegalStateException("Failed to hash token", e);
    }
  }

  private void checkRateLimit(String key, int limit, Duration window) {
    Long count = redisTemplate.opsForValue().increment(key);
    if (count != null && count == 1) {
      redisTemplate.expire(key, window);
    }
    if (count != null && count > limit) {
      throw new BusinessException(ErrorCode.AUTH_RATE_LIMITED);
    }
  }

  private boolean isRateLimited(String key, int limit) {
    String val = redisTemplate.opsForValue().get(key);
    if (val == null) return false;
    try {
      return Long.parseLong(val) >= limit;
    } catch (Exception e) {
      return false;
    }
  }

  private void incrementWithTtl(String key, Duration window) {
    Long count = redisTemplate.opsForValue().increment(key);
    if (count != null && count == 1) {
      redisTemplate.expire(key, window);
    }
  }
}
