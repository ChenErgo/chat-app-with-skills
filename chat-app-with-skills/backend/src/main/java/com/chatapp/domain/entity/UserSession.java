package com.chatapp.domain.entity;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("user_session")
public class UserSession {
  @TableId
  private Long id;

  @TableField("user_id")
  private Long userId;

  @TableField("device_id")
  private String deviceId;

  @TableField("refresh_token_hash")
  private String refreshTokenHash;

  @TableField("expires_at")
  private LocalDateTime expiresAt;

  @TableField("revoked_at")
  private LocalDateTime revokedAt;

  @TableField(fill = FieldFill.INSERT)
  private LocalDateTime createdAt;

  @TableField(fill = FieldFill.INSERT_UPDATE)
  private LocalDateTime updatedAt;
}
