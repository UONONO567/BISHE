package com.jingjie.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.jingjie.entity.Product;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface ProductMapper extends BaseMapper<Product> {
}
