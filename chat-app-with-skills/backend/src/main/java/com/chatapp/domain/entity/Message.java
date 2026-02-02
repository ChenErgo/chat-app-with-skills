package com.chatapp.domain.entity;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("message")
public class Message {
  @TableId
  private Long id;

  @TableField("conversation_id")
  private Long conversationId;

  @TableField("sender_id")
  private Long senderId;

  @TableField("client_msg_id")
  private String clientMsgId;

  private Integer type;

  private String content;

  private Long seq;

  private Integer status;

  @TableField("recall_at")
  private LocalDateTime recallAt;

  @TableField(fill = FieldFill.INSERT)
  private LocalDateTime createdAt;
}
