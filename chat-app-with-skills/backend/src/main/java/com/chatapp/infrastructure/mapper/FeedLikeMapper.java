package com.chatapp.infrastructure.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.chatapp.domain.entity.FeedLike;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface FeedLikeMapper extends BaseMapper<FeedLike> {
}
