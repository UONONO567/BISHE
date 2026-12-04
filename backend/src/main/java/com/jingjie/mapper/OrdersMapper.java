package com.jingjie.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.jingjie.entity.Orders;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface OrdersMapper extends BaseMapper<Orders> {
}
