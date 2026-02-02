package com.chatapp.domain.entity;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("feed_media")
public class FeedMedia {
  @TableId
  private Long id;

  @TableField("post_id")
  private Long postId;

  @TableField("media_id")
  private Long mediaId;

  @TableField("sort_order")
  private Integer sortOrder;

  @TableField(fill = FieldFill.INSERT)
  private LocalDateTime createdAt;
}
