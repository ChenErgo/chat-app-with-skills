package com.chatapp.domain.entity;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("user_device")
public class UserDevice {
  @TableId
  private Long id;

  @TableField("user_id")
  private Long userId;

  @TableField("device_id")
  private String deviceId;

  private String platform;

  @TableField("push_token")
  private String pushToken;

  @TableField("last_seen")
  private LocalDateTime lastSeen;

  @TableField("ip_address")
  private String ipAddress;

  @TableField("user_agent_hash")
  private String userAgentHash;

  @TableField(fill = FieldFill.INSERT)
  private LocalDateTime createdAt;

  @TableField(fill = FieldFill.INSERT_UPDATE)
  private LocalDateTime updatedAt;
}
