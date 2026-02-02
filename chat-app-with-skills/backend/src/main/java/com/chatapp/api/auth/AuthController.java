package com.chatapp.api.auth;

import com.chatapp.api.auth.dto.LoginPasswordRequest;
import com.chatapp.api.auth.dto.LogoutRequest;
import com.chatapp.api.auth.dto.RefreshTokenRequest;
import com.chatapp.api.auth.dto.RegisterRequest;
import com.chatapp.api.auth.dto.SendOtpRequest;
import com.chatapp.api.auth.dto.TokenResponse;
import com.chatapp.api.auth.dto.VerifyOtpRequest;
import com.chatapp.application.auth.AuthService;
import com.chatapp.common.api.ApiResponse;
import com.chatapp.common.context.AuthContext;
import jakarta.validation.Valid;
import java.util.HashMap;
import java.util.Map;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/auth")
public class AuthController {
  private static final Logger log = LoggerFactory.getLogger(AuthController.class);
  private final AuthService authService;

  public AuthController(AuthService authService) {
    this.authService = authService;
  }

  @PostMapping("/register")
  public ApiResponse<TokenResponse> register(@Valid @RequestBody RegisterRequest req) {
    long start = System.currentTimeMillis();
    log.info("auth register start account={} deviceId={} platform={}",
        req.getAccount(), req.getDeviceId(), req.getPlatform());
    try {
      return ApiResponse.ok(authService.register(req));
    } finally {
      log.info("auth register end account={} costMs={}",
          req.getAccount(), System.currentTimeMillis() - start);
    }
  }

  @PostMapping("/login/password")
  public ApiResponse<TokenResponse> loginPassword(@Valid @RequestBody LoginPasswordRequest req) {
    long start = System.currentTimeMillis();
    log.info("auth loginPassword start account={} deviceId={} platform={}",
        req.getAccount(), req.getDeviceId(), req.getPlatform());
    try {
      return ApiResponse.ok(authService.loginPassword(req));
    } finally {
      log.info("auth loginPassword end account={} costMs={}",
          req.getAccount(), System.currentTimeMillis() - start);
    }
  }

  @PostMapping("/login/otp/send")
  public ApiResponse<Map<String, Object>> sendOtp(@Valid @RequestBody SendOtpRequest req) {
    long start = System.currentTimeMillis();
    log.info("auth sendOtp start account={}", req.getAccount());
    authService.sendOtp(req.getAccount());
    log.info("auth sendOtp end account={} costMs={}",
        req.getAccount(), System.currentTimeMillis() - start);
    Map<String, Object> res = new HashMap<>();
    res.put("sent", true);
    return ApiResponse.ok(res);
  }

  @PostMapping("/login/otp/verify")
  public ApiResponse<TokenResponse> verifyOtp(@Valid @RequestBody VerifyOtpRequest req) {
    long start = System.currentTimeMillis();
    log.info("auth verifyOtp start account={} deviceId={} platform={}",
        req.getAccount(), req.getDeviceId(), req.getPlatform());
    try {
      return ApiResponse.ok(authService.loginOtp(req));
    } finally {
      log.info("auth verifyOtp end account={} costMs={}",
          req.getAccount(), System.currentTimeMillis() - start);
    }
  }

  @PostMapping("/token/refresh")
  public ApiResponse<TokenResponse> refresh(@Valid @RequestBody RefreshTokenRequest req) {
    return ApiResponse.ok(authService.refreshToken(req));
  }

  @PostMapping("/logout")
  public ApiResponse<Map<String, Object>> logout(@RequestBody(required = false) LogoutRequest req) {
    String deviceId = req == null ? AuthContext.getDeviceId() : req.getDeviceId();
    if (deviceId != null) {
      authService.logout(deviceId);
    }
    Map<String, Object> res = new HashMap<>();
    res.put("ok", true);
    return ApiResponse.ok(res);
  }

  @GetMapping("/me")
  public ApiResponse<Map<String, Object>> me() {
    Map<String, Object> res = new HashMap<>();
    res.put("user_id", AuthContext.requireUserId());
    return ApiResponse.ok(res);
  }
}
