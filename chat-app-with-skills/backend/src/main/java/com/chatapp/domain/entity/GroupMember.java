package com.chatapp.domain.entity;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("group_member")
public class GroupMember {
  @TableId
  private Long id;

  @TableField("group_id")
  private Long groupId;

  @TableField("user_id")
  private Long userId;

  private Integer role;

  @TableField("join_at")
  private LocalDateTime joinAt;

  @TableField("mute_until")
  private LocalDateTime muteUntil;
}
