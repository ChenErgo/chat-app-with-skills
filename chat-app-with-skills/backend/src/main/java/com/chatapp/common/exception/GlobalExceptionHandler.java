package com.chatapp.common.exception;

import com.chatapp.common.api.ApiResponse;
import com.chatapp.common.error.ErrorCode;
import io.jsonwebtoken.JwtException;
import java.util.Arrays;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.core.env.Environment;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

@RestControllerAdvice
public class GlobalExceptionHandler {
  private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);
  private final Environment env;

  public GlobalExceptionHandler(Environment env) {
    this.env = env;
  }

  @ExceptionHandler(BusinessException.class)
  public ResponseEntity<ApiResponse<Void>> handleBusiness(BusinessException ex) {
    log.warn("Business error: {} {}", ex.getCode(), ex.getMessage());
    HttpStatus status = HttpStatus.BAD_REQUEST;
    if (ErrorCode.UNAUTHORIZED.getCode().equals(ex.getCode())) {
      status = HttpStatus.UNAUTHORIZED;
    } else if (ErrorCode.FORBIDDEN.getCode().equals(ex.getCode())) {
      status = HttpStatus.FORBIDDEN;
    } else if (ErrorCode.NOT_FOUND.getCode().equals(ex.getCode())) {
      status = HttpStatus.NOT_FOUND;
    }
    return ResponseEntity.status(status).body(ApiResponse.error(ex.getCode(), ex.getMessage()));
  }

  @ExceptionHandler(MethodArgumentNotValidException.class)
  @ResponseStatus(HttpStatus.BAD_REQUEST)
  public ApiResponse<Void> handleValidation(MethodArgumentNotValidException ex) {
    StringBuilder sb = new StringBuilder();
    for (FieldError error : ex.getBindingResult().getFieldErrors()) {
      if (sb.length() > 0) sb.append("; ");
      sb.append(error.getField()).append(": ").append(error.getDefaultMessage());
    }
    log.warn("Validation error: {}", sb);
    return ApiResponse.error(ErrorCode.BAD_REQUEST.getCode(), sb.toString());
  }

  @ExceptionHandler(JwtException.class)
  @ResponseStatus(HttpStatus.UNAUTHORIZED)
  public ApiResponse<Void> handleJwt(JwtException ex) {
    log.warn("JWT error: {}", ex.getMessage());
    return ApiResponse.error(ErrorCode.UNAUTHORIZED.getCode(), "Token expired or invalid");
  }

  @ExceptionHandler(Exception.class)
  @ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
  public ApiResponse<Void> handleGeneric(Exception ex) {
    log.error("Unhandled error", ex);
    String message = ErrorCode.INTERNAL_ERROR.getMessage();
    if (isDebugProfile()) {
      message = ex.getMessage() != null ? ex.getMessage() : message;
    }
    return ApiResponse.error(ErrorCode.INTERNAL_ERROR.getCode(), message);
  }

  private boolean isDebugProfile() {
    return Arrays.stream(env.getActiveProfiles()).anyMatch(p -> "local".equals(p) || "dev".equals(p));
  }
}
