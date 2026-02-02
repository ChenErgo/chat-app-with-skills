package com.chatapp.domain.entity;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("conversation_member")
public class ConversationMember {
  @TableId
  private Long id;

  @TableField("conversation_id")
  private Long conversationId;

  @TableField("user_id")
  private Long userId;

  private Integer role;

  @TableField("join_at")
  private LocalDateTime joinAt;

  @TableField("mute_until")
  private LocalDateTime muteUntil;

  @TableField("last_read_seq")
  private Long lastReadSeq;
}
