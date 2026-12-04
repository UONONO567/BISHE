package com.jingjie.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.UpdateWrapper;
import com.jingjie.common.Result;
import com.jingjie.entity.*;
import com.jingjie.mapper.*;
import com.jingjie.security.JwtUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/buyer")
public class BuyerController {

    @Autowired private SysUserMapper sysUserMapper;
    @Autowired private AddressMapper addressMapper;
    @Autowired private ProductMapper productMapper;
    @Autowired private CartMapper cartMapper;
    @Autowired private OrdersMapper ordersMapper;
    @Autowired private OrderItemMapper orderItemMapper;
    @Autowired private ReviewMapper reviewMapper;
    @Autowired private ReturnRequestMapper returnRequestMapper;
    @Autowired private MessageMapper messageMapper;
    @Autowired private JwtUtils jwtUtils;
    @Autowired private PasswordEncoder passwordEncoder;

    private Long getUserId(HttpServletRequest request) {
        String header = request.getHeader("Authorization");
        if (header == null || !header.startsWith("Bearer ")) return null;
        return jwtUtils.getUserId(header.substring(7));
    }

    // ==================== 个人信息 ====================

    @GetMapping("/profile")
    public Result<SysUser> profile(HttpServletRequest request) {
        return Result.success(sysUserMapper.selectById(getUserId(request)));
    }

    @PutMapping("/profile")
    public Result<Void> updateProfile(HttpServletRequest request, @RequestBody SysUser user) {
        user.setId(getUserId(request));
        user.setPassword(null);
        user.setRole(null);
        user.setStatus(null);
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

    // ==================== 收货地址 ====================

    @GetMapping("/addresses")
    public Result<List<Address>> addresses(HttpServletRequest request) {
        return Result.success(addressMapper.selectList(
            new QueryWrapper<Address>().eq("user_id", getUserId(request)).orderByDesc("is_default")));
    }

    @PostMapping("/address")
    public Result<Void> addAddress(HttpServletRequest request, @RequestBody Address address) {
        address.setUserId(getUserId(request));
        if (address.getIsDefault() != null && address.getIsDefault() == 1) {
            addressMapper.update(null, new UpdateWrapper<Address>()
                .eq("user_id", address.getUserId()).set("is_default", 0));
        }
        addressMapper.insert(address);
        return Result.success();
    }

    @PutMapping("/address/{id}")
    public Result<Void> updateAddress(HttpServletRequest request, @PathVariable Long id, @RequestBody Address address) {
        address.setId(id);
        address.setUserId(getUserId(request));
        if (address.getIsDefault() != null && address.getIsDefault() == 1) {
            addressMapper.update(null, new UpdateWrapper<Address>()
                .eq("user_id", address.getUserId()).set("is_default", 0));
        }
        addressMapper.updateById(address);
        return Result.success();
    }

    @DeleteMapping("/address/{id}")
    public Result<Void> deleteAddress(HttpServletRequest request, @PathVariable Long id) {
        Address addr = addressMapper.selectById(id);
        if (addr == null || !addr.getUserId().equals(getUserId(request))) return Result.error("地址不存在");
        addressMapper.deleteById(id);
        return Result.success();
    }

    // ==================== 购物车 ====================

    @GetMapping("/cart")
    public Result<List<Map<String, Object>>> cart(HttpServletRequest request) {
        Long uid = getUserId(request);
        List<Cart> carts = cartMapper.selectList(new QueryWrapper<Cart>().eq("user_id", uid));
        if (carts.isEmpty()) return Result.success(new ArrayList<>());
        List<Long> productIds = carts.stream().map(Cart::getProductId).distinct().collect(Collectors.toList());
        Map<Long, Product> productMap = productMapper.selectBatchIds(productIds).stream()
            .collect(Collectors.toMap(Product::getId, p -> p));
        List<Map<String, Object>> list = new ArrayList<>();
        for (Cart c : carts) {
            Product p = productMap.get(c.getProductId());
            if (p != null) {
                Map<String, Object> item = new HashMap<>();
                item.put("cart", c);
                item.put("product", p);
                list.add(item);
            }
        }
        return Result.success(list);
    }

    @PostMapping("/cart")
    public Result<Void> addToCart(HttpServletRequest request, @RequestBody Map<String, Object> body) {
        Long uid = getUserId(request);
        Long productId = Long.valueOf(body.get("productId").toString());
        Integer quantity = body.get("quantity") != null ? Integer.valueOf(body.get("quantity").toString()) : 1;
        Cart exist = cartMapper.selectOne(new QueryWrapper<Cart>()
            .eq("user_id", uid).eq("product_id", productId));
        if (exist != null) {
            exist.setQuantity(exist.getQuantity() + quantity);
            cartMapper.updateById(exist);
        } else {
            Cart cart = new Cart();
            cart.setUserId(uid);
            cart.setProductId(productId);
            cart.setQuantity(quantity);
            cart.setSelected(1);
            cartMapper.insert(cart);
        }
        return Result.success();
    }

    @PutMapping("/cart/{id}")
    public Result<Void> updateCart(HttpServletRequest request, @PathVariable Long id, @RequestBody Cart cart) {
        Cart exist = cartMapper.selectById(id);
        if (exist == null || !exist.getUserId().equals(getUserId(request))) return Result.error("购物车项不存在");
        cart.setId(id);
        cart.setUserId(getUserId(request));
        cartMapper.updateById(cart);
        return Result.success();
    }

    @DeleteMapping("/cart/{id}")
    public Result<Void> deleteCart(HttpServletRequest request, @PathVariable Long id) {
        Cart exist = cartMapper.selectById(id);
        if (exist == null || !exist.getUserId().equals(getUserId(request))) return Result.error("购物车项不存在");
        cartMapper.deleteById(id);
        return Result.success();
    }

    // ==================== 订单 ====================

    @PostMapping("/order/checkout")
    @Transactional
    public Result<Map<String, Object>> checkout(HttpServletRequest request, @RequestBody Map<String, Object> body) {
        Long uid = getUserId(request);
        List<Integer> cartIds = (List<Integer>) body.get("cartIds");
        Long addressId = body.get("addressId") != null ? Long.valueOf(body.get("addressId").toString()) : null;
        String remark = body.get("remark") != null ? body.get("remark").toString() : null;

        List<Cart> selectedCarts;
        if (cartIds != null && !cartIds.isEmpty()) {
            selectedCarts = cartMapper.selectBatchIds(
                cartIds.stream().map(Long::valueOf).collect(Collectors.toList()));
            selectedCarts.removeIf(c -> !c.getUserId().equals(uid));
        } else {
            selectedCarts = cartMapper.selectList(new QueryWrapper<Cart>().eq("user_id", uid).eq("selected", 1));
        }
        if (selectedCarts.isEmpty()) return Result.error("请选择商品");

        List<Long> productIds = selectedCarts.stream().map(Cart::getProductId).distinct().collect(Collectors.toList());
        Map<Long, Product> productMap = productMapper.selectBatchIds(productIds).stream()
            .collect(Collectors.toMap(Product::getId, p -> p));

        Map<Long, List<Cart>> byMerchant = new HashMap<>();
        for (Cart c : selectedCarts) {
            Product p = productMap.get(c.getProductId());
            if (p == null || p.getStatus() == 0) continue;
            byMerchant.computeIfAbsent(p.getMerchantId(), k -> new ArrayList<>()).add(c);
        }

        Address addr = addressId != null ? addressMapper.selectById(addressId) : null;
        List<Long> orderIds = new ArrayList<>();

        for (Map.Entry<Long, List<Cart>> entry : byMerchant.entrySet()) {
            BigDecimal total = BigDecimal.ZERO;
            List<OrderItem> items = new ArrayList<>();
            for (Cart c : entry.getValue()) {
                Product p = productMap.get(c.getProductId());
                if (p.getStock() < c.getQuantity()) {
                    return Result.error(p.getName() + " 库存不足");
                }
                total = total.add(p.getPrice().multiply(BigDecimal.valueOf(c.getQuantity())));
                OrderItem oi = new OrderItem();
                oi.setProductId(p.getId());
                oi.setProductName(p.getName());
                oi.setProductImage(p.getMainImage());
                oi.setPrice(p.getPrice());
                oi.setQuantity(c.getQuantity());
                items.add(oi);
            }
            Orders order = new Orders();
            order.setOrderNo("JJ" + System.currentTimeMillis() + new Random().nextInt(1000));
            order.setUserId(uid);
            order.setMerchantId(entry.getKey());
            order.setTotalAmount(total);
            order.setStatus(0);
            if (addr != null) {
                order.setAddressId(addr.getId());
                order.setReceiver(addr.getReceiver());
                order.setPhone(addr.getPhone());
                order.setAddressDetail(addr.getProvince() + addr.getCity() + addr.getDistrict() + addr.getDetail());
            }
            order.setRemark(remark);
            ordersMapper.insert(order);
            for (OrderItem oi : items) {
                oi.setOrderId(order.getId());
                orderItemMapper.insert(oi);
                Product p = productMap.get(oi.getProductId());
                p.setStock(p.getStock() - oi.getQuantity());
                p.setSales(p.getSales() + oi.getQuantity());
                productMapper.updateById(p);
            }
            orderIds.add(order.getId());
            for (Cart c : entry.getValue()) {
                cartMapper.deleteById(c.getId());
            }
        }
        Map<String, Object> data = new HashMap<>();
        data.put("orderIds", orderIds);
        return Result.success("下单成功", data);
    }

    @PostMapping("/order/buy-now")
    @Transactional
    public Result<Map<String, Object>> buyNow(HttpServletRequest request, @RequestBody Map<String, Object> body) {
        Long uid = getUserId(request);
        Long productId = Long.valueOf(body.get("productId").toString());
        Integer quantity = Integer.valueOf(body.get("quantity").toString());
        Long addressId = body.get("addressId") != null ? Long.valueOf(body.get("addressId").toString()) : null;

        Product p = productMapper.selectById(productId);
        if (p == null || p.getStatus() == 0) return Result.error("商品不存在");
        if (p.getStock() < quantity) return Result.error("库存不足");

        Address addr = addressId != null ? addressMapper.selectById(addressId) : null;
        Orders order = new Orders();
        order.setOrderNo("JJ" + System.currentTimeMillis() + new Random().nextInt(1000));
        order.setUserId(uid);
        order.setMerchantId(p.getMerchantId());
        order.setTotalAmount(p.getPrice().multiply(BigDecimal.valueOf(quantity)));
        order.setStatus(0);
        if (addr != null) {
            order.setAddressId(addr.getId());
            order.setReceiver(addr.getReceiver());
            order.setPhone(addr.getPhone());
            order.setAddressDetail(addr.getProvince() + addr.getCity() + addr.getDistrict() + addr.getDetail());
        }
        ordersMapper.insert(order);

        OrderItem oi = new OrderItem();
        oi.setOrderId(order.getId());
        oi.setProductId(p.getId());
        oi.setProductName(p.getName());
        oi.setProductImage(p.getMainImage());
        oi.setPrice(p.getPrice());
        oi.setQuantity(quantity);
        orderItemMapper.insert(oi);

        p.setStock(p.getStock() - quantity);
        p.setSales(p.getSales() + quantity);
        productMapper.updateById(p);

        Map<String, Object> data = new HashMap<>();
        data.put("orderIds", Collections.singletonList(order.getId()));
        return Result.success("下单成功", data);
    }

    @GetMapping("/orders")
    public Result<List<Map<String, Object>>> orders(HttpServletRequest request,
            @RequestParam(required = false) Integer status) {
        Long uid = getUserId(request);
        QueryWrapper<Orders> qw = new QueryWrapper<Orders>().eq("user_id", uid).orderByDesc("create_time");
        if (status != null) qw.eq("status", status);
        List<Orders> orders = ordersMapper.selectList(qw);
        if (orders.isEmpty()) return Result.success(new ArrayList<>());
        List<Long> orderIds = orders.stream().map(Orders::getId).collect(Collectors.toList());
        List<OrderItem> allItems = orderItemMapper.selectList(
            new QueryWrapper<OrderItem>().in("order_id", orderIds));
        Map<Long, List<OrderItem>> itemMap = allItems.stream().collect(Collectors.groupingBy(OrderItem::getOrderId));
        List<Map<String, Object>> list = new ArrayList<>();
        for (Orders o : orders) {
            Map<String, Object> m = new HashMap<>();
            m.put("order", o);
            m.put("items", itemMap.getOrDefault(o.getId(), new ArrayList<>()));
            list.add(m);
        }
        return Result.success(list);
    }

    @GetMapping("/order/{id}")
    public Result<Map<String, Object>> orderDetail(HttpServletRequest request, @PathVariable Long id) {
        Orders order = ordersMapper.selectById(id);
        if (order == null || !order.getUserId().equals(getUserId(request))) return Result.error("订单不存在");
        Map<String, Object> data = new HashMap<>();
        data.put("order", order);
        data.put("items", orderItemMapper.selectList(new QueryWrapper<OrderItem>().eq("order_id", id)));
        return Result.success(data);
    }

    @PutMapping("/order/{id}/pay")
    public Result<Void> payOrder(HttpServletRequest request, @PathVariable Long id) {
        Orders order = ordersMapper.selectById(id);
        if (order == null || !order.getUserId().equals(getUserId(request))) return Result.error("订单不存在");
        order.setStatus(1);
        order.setPayTime(LocalDateTime.now());
        ordersMapper.updateById(order);
        return Result.success();
    }

    @PutMapping("/order/{id}/cancel")
    @Transactional
    public Result<Void> cancelOrder(HttpServletRequest request, @PathVariable Long id) {
        Orders order = ordersMapper.selectById(id);
        if (order == null || !order.getUserId().equals(getUserId(request))) return Result.error("订单不存在");
        if (order.getStatus() != 0) return Result.error("只能取消待付款订单");
        order.setStatus(4);
        ordersMapper.updateById(order);
        // restore stock
        List<OrderItem> items = orderItemMapper.selectList(new QueryWrapper<OrderItem>().eq("order_id", id));
        for (OrderItem oi : items) {
            Product p = productMapper.selectById(oi.getProductId());
            if (p != null) {
                p.setStock(p.getStock() + oi.getQuantity());
                p.setSales(p.getSales() - oi.getQuantity());
                productMapper.updateById(p);
            }
        }
        return Result.success();
    }

    @PutMapping("/order/{id}/confirm")
    public Result<Void> confirmReceive(HttpServletRequest request, @PathVariable Long id) {
        Orders order = ordersMapper.selectById(id);
        if (order == null || !order.getUserId().equals(getUserId(request))) return Result.error("订单不存在");
        if (order.getStatus() != 2) return Result.error("只能确认待收货订单");
        order.setStatus(3);
        order.setReceiveTime(LocalDateTime.now());
        ordersMapper.updateById(order);
        return Result.success();
    }

    @PostMapping("/order/{id}/review")
    public Result<Void> reviewOrder(HttpServletRequest request, @PathVariable Long id, @RequestBody Review review) {
        Orders order = ordersMapper.selectById(id);
        if (order == null || !order.getUserId().equals(getUserId(request))) return Result.error("订单不存在");
        if (order.getStatus() != 3) return Result.error("订单完成后才能评价");
        List<OrderItem> items = orderItemMapper.selectList(new QueryWrapper<OrderItem>().eq("order_id", id));
        for (OrderItem oi : items) {
            Review r = new Review();
            r.setOrderId(id);
            r.setProductId(oi.getProductId());
            r.setUserId(getUserId(request));
            r.setMerchantId(order.getMerchantId());
            r.setRating(review.getRating());
            r.setContent(review.getContent());
            reviewMapper.insert(r);
        }
        return Result.success();
    }

    @PostMapping("/order/{id}/return")
    public Result<Void> returnOrder(HttpServletRequest request, @PathVariable Long id, @RequestBody Map<String, String> body) {
        Orders order = ordersMapper.selectById(id);
        if (order == null || !order.getUserId().equals(getUserId(request))) return Result.error("订单不存在");
        if (order.getStatus() != 2 && order.getStatus() != 3) return Result.error("当前状态不能申请退货");
        ReturnRequest rr = new ReturnRequest();
        rr.setOrderId(id);
        rr.setUserId(getUserId(request));
        rr.setReason(body.get("reason"));
        rr.setStatus(0);
        returnRequestMapper.insert(rr);
        order.setStatus(5);
        ordersMapper.updateById(order);
        return Result.success();
    }

    // ==================== 留言反馈 ====================

    @PostMapping("/message")
    public Result<Void> postMessage(HttpServletRequest request, @RequestBody Map<String, String> body) {
        Message msg = new Message();
        msg.setUserId(getUserId(request));
        msg.setContent(body.get("content"));
        messageMapper.insert(msg);
        return Result.success();
    }

    @GetMapping("/messages")
    public Result<List<Message>> myMessages(HttpServletRequest request) {
        return Result.success(messageMapper.selectList(
            new QueryWrapper<Message>().eq("user_id", getUserId(request)).orderByDesc("create_time")));
    }
}
