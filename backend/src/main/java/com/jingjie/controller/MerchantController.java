package com.jingjie.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.UpdateWrapper;
import com.jingjie.common.Result;
import com.jingjie.entity.*;
import com.jingjie.mapper.*;
import com.jingjie.security.JwtUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.*;

@RestController
@RequestMapping("/api/merchant")
public class MerchantController {

    @Autowired private SysUserMapper sysUserMapper;
    @Autowired private MerchantInfoMapper merchantInfoMapper;
    @Autowired private ProductMapper productMapper;
    @Autowired private OrdersMapper ordersMapper;
    @Autowired private OrderItemMapper orderItemMapper;
    @Autowired private ReviewMapper reviewMapper;
    @Autowired private ReturnRequestMapper returnRequestMapper;
    @Autowired private JwtUtils jwtUtils;
    @Autowired private PasswordEncoder passwordEncoder;

    private Long getUserId(HttpServletRequest request) {
        String token = request.getHeader("Authorization").substring(7);
        return jwtUtils.getUserId(token);
    }

    // ==================== 首页数据 ====================

    @GetMapping("/dashboard")
    public Result<Map<String, Object>> dashboard(HttpServletRequest request) {
        Long uid = getUserId(request);
        Map<String, Object> data = new HashMap<>();
        List<Orders> allOrders = ordersMapper.selectList(new QueryWrapper<Orders>().eq("merchant_id", uid));
        BigDecimal totalSales = BigDecimal.ZERO;
        int orderCount = allOrders.size();
        int pendingShip = 0;
        for (Orders o : allOrders) {
            if (o.getStatus() >= 1 && o.getStatus() <= 3) {
                totalSales = totalSales.add(o.getTotalAmount());
            }
            if (o.getStatus() == 1) pendingShip++;
        }
        data.put("totalSales", totalSales);
        data.put("orderCount", orderCount);
        data.put("pendingShip", pendingShip);
        data.put("productCount", productMapper.selectCount(new QueryWrapper<Product>().eq("merchant_id", uid)));

        List<Product> products = productMapper.selectList(
            new QueryWrapper<Product>().eq("merchant_id", uid).orderByDesc("sales").last("LIMIT 5"));
        data.put("topProducts", products);

        List<Map<String, Object>> monthlyOrders = new ArrayList<>();
        for (int i = 5; i >= 0; i--) {
            Map<String, Object> m = new HashMap<>();
            m.put("month", LocalDateTime.now().minusMonths(i).getMonthValue() + "月");
            m.put("count", 0);
            monthlyOrders.add(m);
        }
        data.put("monthlyOrders", monthlyOrders);
        return Result.success(data);
    }

    // ==================== 商户信息 ====================

    @GetMapping("/info")
    public Result<Map<String, Object>> info(HttpServletRequest request) {
        Long uid = getUserId(request);
        Map<String, Object> data = new HashMap<>();
        data.put("user", sysUserMapper.selectById(uid));
        data.put("merchant", merchantInfoMapper.selectOne(
            new QueryWrapper<MerchantInfo>().eq("user_id", uid)));
        return Result.success(data);
    }

    @PutMapping("/info")
    public Result<Void> updateInfo(HttpServletRequest request, @RequestBody Map<String, String> body) {
        Long uid = getUserId(request);
        MerchantInfo mi = merchantInfoMapper.selectOne(new QueryWrapper<MerchantInfo>().eq("user_id", uid));
        if (mi != null) {
            mi.setShopDesc(body.get("shopDesc"));
            if (body.get("shopName") != null) mi.setShopName(body.get("shopName"));
            merchantInfoMapper.updateById(mi);
        }
        SysUser user = sysUserMapper.selectById(uid);
        if (body.get("nickname") != null) user.setNickname(body.get("nickname"));
        if (body.get("phone") != null) user.setPhone(body.get("phone"));
        sysUserMapper.updateById(user);
        return Result.success();
    }

    @PutMapping("/password")
    public Result<Void> changePassword(HttpServletRequest request, @RequestBody Map<String, String> body) {
        Long uid = getUserId(request);
        SysUser user = sysUserMapper.selectById(uid);
        if (!passwordEncoder.matches(body.get("oldPassword"), user.getPassword())) {
            return Result.error("原密码错误");
        }
        user.setPassword(passwordEncoder.encode(body.get("newPassword")));
        sysUserMapper.updateById(user);
        return Result.success();
    }

    // ==================== 商品管理 ====================

    @GetMapping("/products")
    public Result<List<Product>> products(HttpServletRequest request) {
        return Result.success(productMapper.selectList(
            new QueryWrapper<Product>().eq("merchant_id", getUserId(request)).orderByDesc("create_time")));
    }

    @PostMapping("/product")
    public Result<Void> addProduct(HttpServletRequest request, @RequestBody Product product) {
        product.setMerchantId(getUserId(request));
        if (product.getStatus() == null) product.setStatus(1);
        if (product.getSales() == null) product.setSales(0);
        productMapper.insert(product);
        return Result.success();
    }

    @PutMapping("/product/{id}")
    public Result<Void> updateProduct(HttpServletRequest request, @PathVariable Long id, @RequestBody Product product) {
        Product exist = productMapper.selectById(id);
        if (exist == null || !exist.getMerchantId().equals(getUserId(request))) {
            return Result.error("商品不存在");
        }
        product.setId(id);
        product.setMerchantId(getUserId(request));
        productMapper.updateById(product);
        return Result.success();
    }

    @DeleteMapping("/product/{id}")
    public Result<Void> deleteProduct(HttpServletRequest request, @PathVariable Long id) {
        Product exist = productMapper.selectById(id);
        if (exist == null || !exist.getMerchantId().equals(getUserId(request))) {
            return Result.error("商品不存在");
        }
        productMapper.deleteById(id);
        return Result.success();
    }

    // ==================== 订单管理 ====================

    @GetMapping("/orders")
    public Result<List<Map<String, Object>>> orders(HttpServletRequest request,
            @RequestParam(required = false) Integer status) {
        Long uid = getUserId(request);
        QueryWrapper<Orders> qw = new QueryWrapper<Orders>().eq("merchant_id", uid).orderByDesc("create_time");
        if (status != null) qw.eq("status", status);
        List<Orders> orders = ordersMapper.selectList(qw);
        List<Map<String, Object>> list = new ArrayList<>();
        for (Orders o : orders) {
            Map<String, Object> m = new HashMap<>();
            m.put("order", o);
            m.put("items", orderItemMapper.selectList(new QueryWrapper<OrderItem>().eq("order_id", o.getId())));
            SysUser buyer = sysUserMapper.selectById(o.getUserId());
            m.put("buyerName", buyer != null ? buyer.getNickname() : "");
            list.add(m);
        }
        return Result.success(list);
    }

    @GetMapping("/order/{id}")
    public Result<Map<String, Object>> orderDetail(HttpServletRequest request, @PathVariable Long id) {
        Orders order = ordersMapper.selectById(id);
        if (order == null || !order.getMerchantId().equals(getUserId(request))) return Result.error("订单不存在");
        Map<String, Object> data = new HashMap<>();
        data.put("order", order);
        data.put("items", orderItemMapper.selectList(new QueryWrapper<OrderItem>().eq("order_id", id)));
        return Result.success(data);
    }

    @PutMapping("/order/{id}/ship")
    public Result<Void> shipOrder(HttpServletRequest request, @PathVariable Long id) {
        Orders order = ordersMapper.selectById(id);
        if (order == null || !order.getMerchantId().equals(getUserId(request))) return Result.error("订单不存在");
        if (order.getStatus() != 1) return Result.error("只能发货待发货订单");
        order.setStatus(2);
        order.setShipTime(LocalDateTime.now());
        ordersMapper.updateById(order);
        return Result.success();
    }

    // ==================== 退货处理 ====================

    @GetMapping("/returns")
    public Result<List<Map<String, Object>>> returns(HttpServletRequest request) {
        Long uid = getUserId(request);
        List<Orders> orders = ordersMapper.selectList(new QueryWrapper<Orders>().eq("merchant_id", uid));
        List<Long> orderIds = new ArrayList<>();
        for (Orders o : orders) orderIds.add(o.getId());
        if (orderIds.isEmpty()) return Result.success(Collections.emptyList());
        List<ReturnRequest> returns = returnRequestMapper.selectList(
            new QueryWrapper<ReturnRequest>().in("order_id", orderIds).orderByDesc("create_time"));
        List<Map<String, Object>> list = new ArrayList<>();
        for (ReturnRequest r : returns) {
            Map<String, Object> m = new HashMap<>();
            m.put("returnRequest", r);
            m.put("order", ordersMapper.selectById(r.getOrderId()));
            list.add(m);
        }
        return Result.success(list);
    }

    @PutMapping("/return/{id}")
    public Result<Void> handleReturn(HttpServletRequest request, @PathVariable Long id, @RequestBody Map<String, Object> body) {
        ReturnRequest rr = returnRequestMapper.selectById(id);
        if (rr == null) return Result.error("退货申请不存在");
        Orders order = ordersMapper.selectById(rr.getOrderId());
        if (order == null || !order.getMerchantId().equals(getUserId(request))) return Result.error("无权操作");
        Integer action = Integer.valueOf(body.get("action").toString());
        rr.setStatus(action);
        rr.setHandleRemark(body.get("remark") != null ? body.get("remark").toString() : null);
        rr.setHandleTime(LocalDateTime.now());
        returnRequestMapper.updateById(rr);
        if (action == 1) {
            order.setStatus(6);
        } else {
            order.setStatus(3);
        }
        ordersMapper.updateById(order);
        return Result.success();
    }

    // ==================== 评价管理 ====================

    @GetMapping("/reviews")
    public Result<List<Map<String, Object>>> reviews(HttpServletRequest request) {
        Long uid = getUserId(request);
        List<Review> reviews = reviewMapper.selectList(
            new QueryWrapper<Review>().eq("merchant_id", uid).orderByDesc("create_time"));
        List<Map<String, Object>> list = new ArrayList<>();
        for (Review r : reviews) {
            Map<String, Object> m = new HashMap<>();
            m.put("review", r);
            m.put("product", productMapper.selectById(r.getProductId()));
            SysUser user = sysUserMapper.selectById(r.getUserId());
            m.put("userName", user != null ? user.getNickname() : "");
            list.add(m);
        }
        return Result.success(list);
    }

    @PutMapping("/review/{id}/reply")
    public Result<Void> replyReview(HttpServletRequest request, @PathVariable Long id, @RequestBody Map<String, String> body) {
        Review r = reviewMapper.selectById(id);
        if (r == null || !r.getMerchantId().equals(getUserId(request))) return Result.error("评价不存在");
        r.setReply(body.get("reply"));
        r.setReplyTime(LocalDateTime.now());
        reviewMapper.updateById(r);
        return Result.success();
    }
}
