package com.chatapp.config;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.context.annotation.Configuration;

@Configuration
@MapperScan("com.chatapp.infrastructure.mapper")
public class MybatisPlusConfig {
}
