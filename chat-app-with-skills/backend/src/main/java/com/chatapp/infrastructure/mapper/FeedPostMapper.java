package com.chatapp.infrastructure.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.chatapp.domain.entity.FeedPost;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface FeedPostMapper extends BaseMapper<FeedPost> {
}
