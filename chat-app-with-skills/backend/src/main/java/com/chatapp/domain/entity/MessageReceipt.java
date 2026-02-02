package com.chatapp.domain.entity;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("message_receipt")
public class MessageReceipt {
  @TableId
  private Long id;

  @TableField("message_id")
  private Long messageId;

  @TableField("user_id")
  private Long userId;

  @TableField("delivered_at")
  private LocalDateTime deliveredAt;

  @TableField("read_at")
  private LocalDateTime readAt;
}
