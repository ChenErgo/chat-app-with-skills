package com.chatapp.domain.entity;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("`group`")
public class Group {
  @TableId
  private Long id;

  @TableField("owner_id")
  private Long ownerId;

  private String name;

  @TableField("avatar_media_id")
  private Long avatarMediaId;

  private String notice;

  @TableField("max_members")
  private Integer maxMembers;

  @TableField(fill = FieldFill.INSERT)
  private LocalDateTime createdAt;

  @TableField(fill = FieldFill.INSERT_UPDATE)
  private LocalDateTime updatedAt;
}
