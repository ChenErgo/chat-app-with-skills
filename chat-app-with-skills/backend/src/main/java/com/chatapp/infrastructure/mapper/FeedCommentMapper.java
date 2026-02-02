package com.chatapp.infrastructure.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.chatapp.domain.entity.FeedComment;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface FeedCommentMapper extends BaseMapper<FeedComment> {
}
