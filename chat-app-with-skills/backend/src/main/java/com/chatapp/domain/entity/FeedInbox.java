package com.chatapp.domain.entity;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("feed_inbox")
public class FeedInbox {
  @TableId
  private Long id;

  @TableField("user_id")
  private Long userId;

  @TableField("post_id")
  private Long postId;

  @TableField(fill = FieldFill.INSERT)
  private LocalDateTime createdAt;
}
