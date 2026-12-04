package com.jingjie.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.UpdateWrapper;
import com.jingjie.common.Result;
import com.jingjie.entity.*;
import com.jingjie.mapper.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.*;

@RestController
@RequestMapping("/api/admin")
public class AdminController {

    @Autowired private SysUserMapper sysUserMapper;
    @Autowired private MerchantInfoMapper merchantInfoMapper;
    @Autowired private CategoryMapper categoryMapper;
    @Autowired private ProductMapper productMapper;
    @Autowired private MessageMapper messageMapper;
    @Autowired private CarouselMapper carouselMapper;
    @Autowired private AnnouncementMapper announcementMapper;
    @Autowired private PasswordEncoder passwordEncoder;

    // ==================== 用户管理 ====================

    @GetMapping("/users")
    public Result<List<SysUser>> users(@RequestParam(required = false) String keyword) {
        QueryWrapper<SysUser> qw = new QueryWrapper<SysUser>().eq("role", 0).orderByDesc("create_time");
        if (keyword != null && !keyword.isEmpty()) {
            qw.and(w -> w.like("username", keyword).or().like("nickname", keyword).or().like("phone", keyword));
        }
        return Result.success(sysUserMapper.selectList(qw));
    }

    @PutMapping("/user/{id}/reset-password")
    public Result<Void> resetPassword(@PathVariable Long id) {
        SysUser user = sysUserMapper.selectById(id);
        if (user == null) return Result.error("用户不存在");
        user.setPassword(passwordEncoder.encode("123456"));
        sysUserMapper.updateById(user);
        return Result.success("密码已重置为123456", null);
    }

    @PutMapping("/user/{id}/status")
    public Result<Void> updateUserStatus(@PathVariable Long id, @RequestBody Map<String, Integer> body) {
        SysUser user = sysUserMapper.selectById(id);
        if (user == null) return Result.error("用户不存在");
        user.setStatus(body.get("status"));
        sysUserMapper.updateById(user);
        return Result.success();
    }

    // ==================== 商户管理 ====================

    @GetMapping("/merchants")
    public Result<List<Map<String, Object>>> merchants(@RequestParam(required = false) Integer auditStatus) {
        QueryWrapper<MerchantInfo> qw = new QueryWrapper<MerchantInfo>().orderByDesc("create_time");
        if (auditStatus != null) qw.eq("audit_status", auditStatus);
        List<MerchantInfo> list = merchantInfoMapper.selectList(qw);
        List<Map<String, Object>> result = new ArrayList<>();
        for (MerchantInfo mi : list) {
            Map<String, Object> m = new HashMap<>();
            m.put("merchant", mi);
            m.put("user", sysUserMapper.selectById(mi.getUserId()));
            result.add(m);
        }
        return Result.success(result);
    }

    @PutMapping("/merchant/{id}/audit")
    public Result<Void> auditMerchant(@PathVariable Long id, @RequestBody Map<String, Integer> body) {
        MerchantInfo mi = merchantInfoMapper.selectById(id);
        if (mi == null) return Result.error("商户不存在");
        mi.setAuditStatus(body.get("auditStatus"));
        merchantInfoMapper.updateById(mi);
        return Result.success();
    }

    @PutMapping("/merchant/{id}")
    public Result<Void> updateMerchant(@PathVariable Long id, @RequestBody MerchantInfo mi) {
        mi.setId(id);
        merchantInfoMapper.updateById(mi);
        return Result.success();
    }

    @DeleteMapping("/merchant/{id}")
    public Result<Void> deleteMerchant(@PathVariable Long id) {
        MerchantInfo mi = merchantInfoMapper.selectById(id);
        if (mi != null) {
            merchantInfoMapper.deleteById(id);
            sysUserMapper.deleteById(mi.getUserId());
        }
        return Result.success();
    }

    @PutMapping("/merchant/{id}/status")
    public Result<Void> updateMerchantStatus(@PathVariable Long id, @RequestBody Map<String, Integer> body) {
        MerchantInfo mi = merchantInfoMapper.selectById(id);
        if (mi == null) return Result.error("商户不存在");
        SysUser user = sysUserMapper.selectById(mi.getUserId());
        if (user != null) {
            user.setStatus(body.get("status"));
            sysUserMapper.updateById(user);
        }
        return Result.success();
    }

    // ==================== 商品分类管理 ====================

    @GetMapping("/categories")
    public Result<List<Category>> categories() {
        return Result.success(categoryMapper.selectList(new QueryWrapper<Category>().orderByAsc("sort_order")));
    }

    @PostMapping("/category")
    public Result<Void> addCategory(@RequestBody Category category) {
        categoryMapper.insert(category);
        return Result.success();
    }

    @PutMapping("/category/{id}")
    public Result<Void> updateCategory(@PathVariable Long id, @RequestBody Category category) {
        category.setId(id);
        categoryMapper.updateById(category);
        return Result.success();
    }

    @DeleteMapping("/category/{id}")
    public Result<Void> deleteCategory(@PathVariable Long id) {
        categoryMapper.deleteById(id);
        return Result.success();
    }

    // ==================== 留言管理 ====================

    @GetMapping("/messages")
    public Result<List<Map<String, Object>>> messages() {
        List<Message> messages = messageMapper.selectList(new QueryWrapper<Message>().orderByDesc("create_time"));
        List<Map<String, Object>> result = new ArrayList<>();
        for (Message m : messages) {
            Map<String, Object> map = new HashMap<>();
            map.put("message", m);
            SysUser user = sysUserMapper.selectById(m.getUserId());
            map.put("userName", user != null ? user.getNickname() : "");
            result.add(map);
        }
        return Result.success(result);
    }

    @PutMapping("/message/{id}/reply")
    public Result<Void> replyMessage(@PathVariable Long id, @RequestBody Map<String, String> body) {
        Message m = messageMapper.selectById(id);
        if (m == null) return Result.error("留言不存在");
        m.setReply(body.get("reply"));
        m.setReplyTime(LocalDateTime.now());
        messageMapper.updateById(m);
        return Result.success();
    }

    @DeleteMapping("/message/{id}")
    public Result<Void> deleteMessage(@PathVariable Long id) {
        messageMapper.deleteById(id);
        return Result.success();
    }

    // ==================== 轮播图管理 ====================

    @GetMapping("/carousels")
    public Result<List<Carousel>> carousels() {
        return Result.success(carouselMapper.selectList(new QueryWrapper<Carousel>().orderByAsc("sort_order")));
    }

    @PostMapping("/carousel")
    public Result<Void> addCarousel(@RequestBody Carousel carousel) {
        carouselMapper.insert(carousel);
        return Result.success();
    }

    @PutMapping("/carousel/{id}")
    public Result<Void> updateCarousel(@PathVariable Long id, @RequestBody Carousel carousel) {
        carousel.setId(id);
        carouselMapper.updateById(carousel);
        return Result.success();
    }

    @DeleteMapping("/carousel/{id}")
    public Result<Void> deleteCarousel(@PathVariable Long id) {
        carouselMapper.deleteById(id);
        return Result.success();
    }

    // ==================== 公告管理 ====================

    @GetMapping("/announcements")
    public Result<List<Announcement>> announcements() {
        return Result.success(announcementMapper.selectList(
            new QueryWrapper<Announcement>().orderByDesc("is_top").orderByDesc("create_time")));
    }

    @PostMapping("/announcement")
    public Result<Void> addAnnouncement(@RequestBody Announcement announcement) {
        announcementMapper.insert(announcement);
        return Result.success();
    }

    @PutMapping("/announcement/{id}")
    public Result<Void> updateAnnouncement(@PathVariable Long id, @RequestBody Announcement announcement) {
        announcement.setId(id);
        announcementMapper.updateById(announcement);
        return Result.success();
    }

    @DeleteMapping("/announcement/{id}")
    public Result<Void> deleteAnnouncement(@PathVariable Long id) {
        announcementMapper.deleteById(id);
        return Result.success();
    }

    // ==================== 商品管理（查看所有） ====================

    @GetMapping("/products")
    public Result<List<Map<String, Object>>> allProducts() {
        List<Product> products = productMapper.selectList(new QueryWrapper<Product>().orderByDesc("create_time"));
        List<Map<String, Object>> result = new ArrayList<>();
        for (Product p : products) {
            Map<String, Object> m = new HashMap<>();
            m.put("product", p);
            m.put("category", p.getCategoryId() != null ? categoryMapper.selectById(p.getCategoryId()) : null);
            MerchantInfo mi = merchantInfoMapper.selectOne(new QueryWrapper<MerchantInfo>().eq("user_id", p.getMerchantId()));
            m.put("shopName", mi != null ? mi.getShopName() : "");
            result.add(m);
        }
        return Result.success(result);
    }
}
