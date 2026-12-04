package com.jingjie.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.jingjie.entity.Message;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface MessageMapper extends BaseMapper<Message> {
}
