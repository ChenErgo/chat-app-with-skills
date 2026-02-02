package com.chatapp.domain.entity;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("feed_comment")
public class FeedComment {
  @TableId
  private Long id;

  @TableField("post_id")
  private Long postId;

  @TableField("user_id")
  private Long userId;

  @TableField("reply_to_comment_id")
  private Long replyToCommentId;

  private String content;

  private Integer deleted;

  @TableField(fill = FieldFill.INSERT)
  private LocalDateTime createdAt;
}
