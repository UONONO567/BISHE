package com.jingjie.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.jingjie.common.Result;
import com.jingjie.entity.*;
import com.jingjie.mapper.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.*;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/public")
public class PublicController {

    @Autowired private ProductMapper productMapper;
    @Autowired private CategoryMapper categoryMapper;
    @Autowired private CarouselMapper carouselMapper;
    @Autowired private AnnouncementMapper announcementMapper;
    @Autowired private ReviewMapper reviewMapper;
    @Autowired private MerchantInfoMapper merchantInfoMapper;

    @GetMapping("/home")
    public Result<Map<String, Object>> home() {
        Map<String, Object> data = new HashMap<>();
        data.put("carousels", carouselMapper.selectList(
            new QueryWrapper<Carousel>().eq("status", 1).orderByAsc("sort_order")));
        data.put("announcements", announcementMapper.selectList(
            new QueryWrapper<Announcement>().orderByDesc("is_top").orderByDesc("create_time").last("LIMIT 5")));
        data.put("recommendProducts", productMapper.selectList(
            new QueryWrapper<Product>().eq("status", 1).in("category_id", 1, 2).orderByDesc("sales").last("LIMIT 8")));
        data.put("hotProducts", productMapper.selectList(
            new QueryWrapper<Product>().eq("status", 1).orderByDesc("sales").last("LIMIT 10")));
        data.put("categories", categoryMapper.selectList(
            new QueryWrapper<Category>().orderByAsc("sort_order")));
        return Result.success(data);
    }

    @GetMapping("/categories")
    public Result<List<Category>> categories() {
        return Result.success(categoryMapper.selectList(
            new QueryWrapper<Category>().orderByAsc("sort_order")));
    }

    @GetMapping("/products")
    public Result<Map<String, Object>> products(
            @RequestParam(required = false) Long categoryId,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String brand,
            @RequestParam(defaultValue = "1") Integer page,
            @RequestParam(defaultValue = "12") Integer size,
            @RequestParam(defaultValue = "sales") String sort) {
        QueryWrapper<Product> qw = new QueryWrapper<>();
        qw.eq("status", 1);
        if (categoryId != null) qw.eq("category_id", categoryId);
        if (keyword != null && !keyword.isEmpty()) {
            qw.and(w -> w.like("name", keyword).or().like("brand", keyword).or().like("model", keyword));
        }
        if (brand != null && !brand.isEmpty()) qw.eq("brand", brand);
        switch (sort) {
            case "price_asc": qw.orderByAsc("price"); break;
            case "price_desc": qw.orderByDesc("price"); break;
            case "newest": qw.orderByDesc("create_time"); break;
            default: qw.orderByDesc("sales");
        }
        Page<Product> p = productMapper.selectPage(new Page<>(page, size), qw);
        Map<String, Object> data = new HashMap<>();
        data.put("list", p.getRecords());
        data.put("total", p.getTotal());
        data.put("page", page);
        data.put("size", size);
        return Result.success(data);
    }

    @GetMapping("/product/{id}")
    public Result<Map<String, Object>> productDetail(@PathVariable Long id) {
        Product product = productMapper.selectById(id);
        if (product == null) return Result.error("商品不存在");
        Map<String, Object> data = new HashMap<>();
        data.put("product", product);
        MerchantInfo mi = merchantInfoMapper.selectOne(
            new QueryWrapper<MerchantInfo>().eq("user_id", product.getMerchantId()));
        data.put("merchant", mi);
        List<Review> reviews = reviewMapper.selectList(
            new QueryWrapper<Review>().eq("product_id", id).orderByDesc("create_time"));
        data.put("reviews", reviews);
        return Result.success(data);
    }

    @GetMapping("/brands")
    public Result<List<String>> brands() {
        List<Product> products = productMapper.selectList(
            new QueryWrapper<Product>().eq("status", 1).select("DISTINCT brand"));
        return Result.success(products.stream().map(Product::getBrand)
            .filter(Objects::nonNull).distinct().collect(Collectors.toList()));
    }

    @GetMapping("/announcements")
    public Result<List<Announcement>> announcements() {
        return Result.success(announcementMapper.selectList(
            new QueryWrapper<Announcement>().orderByDesc("is_top").orderByDesc("create_time")));
    }
}
