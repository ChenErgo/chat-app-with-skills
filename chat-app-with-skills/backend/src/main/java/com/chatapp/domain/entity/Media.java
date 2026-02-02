package com.chatapp.domain.entity;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDateTime;
import lombok.Data;

@Data
@TableName("media")
public class Media {
  @TableId
  private Long id;

  @TableField("owner_id")
  private Long ownerId;

  @TableField("mime_type")
  private String mimeType;

  @TableField("origin_path")
  private String originPath;

  @TableField("origin_size")
  private Long originSize;

  @TableField("origin_width")
  private Integer originWidth;

  @TableField("origin_height")
  private Integer originHeight;

  @TableField("thumb_path")
  private String thumbPath;

  @TableField("thumb_size")
  private Long thumbSize;

  @TableField("thumb_width")
  private Integer thumbWidth;

  @TableField("thumb_height")
  private Integer thumbHeight;

  @TableField("crop_path")
  private String cropPath;

  @TableField("crop_size")
  private Long cropSize;

  @TableField("crop_width")
  private Integer cropWidth;

  @TableField("crop_height")
  private Integer cropHeight;

  private Integer status;

  @TableField(fill = FieldFill.INSERT)
  private LocalDateTime createdAt;

  @TableField(fill = FieldFill.INSERT_UPDATE)
  private LocalDateTime updatedAt;
}
