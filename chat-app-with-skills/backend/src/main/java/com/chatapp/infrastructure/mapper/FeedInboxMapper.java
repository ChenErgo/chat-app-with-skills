package com.chatapp.infrastructure.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.chatapp.domain.entity.FeedInbox;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface FeedInboxMapper extends BaseMapper<FeedInbox> {
}
