package com.jingjie.controller;

import com.jingjie.common.Result;
import com.jingjie.dto.LoginDTO;
import com.jingjie.dto.RegisterDTO;
import com.jingjie.entity.MerchantInfo;
import com.jingjie.entity.SysUser;
import com.jingjie.mapper.MerchantInfoMapper;
import com.jingjie.mapper.SysUserMapper;
import com.jingjie.security.JwtUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    @Autowired
    private SysUserMapper sysUserMapper;
    @Autowired
    private MerchantInfoMapper merchantInfoMapper;
    @Autowired
    private PasswordEncoder passwordEncoder;
    @Autowired
    private JwtUtils jwtUtils;

    @PostMapping("/login")
    public Result<Map<String, Object>> login(@RequestBody LoginDTO dto) {
        SysUser user = sysUserMapper.selectByUsername(dto.getUsername());
        if (user == null) {
            return Result.error("用户不存在");
        }
        if (!passwordEncoder.matches(dto.getPassword(), user.getPassword())) {
            return Result.error("密码错误");
        }
        if (user.getStatus() == 0) {
            return Result.error("账号已被禁用");
        }
        if (user.getRole() == 1) {
            MerchantInfo mi = merchantInfoMapper.selectOne(
                new com.baomidou.mybatisplus.core.conditions.query.QueryWrapper<MerchantInfo>()
                    .eq("user_id", user.getId()));
            if (mi != null && mi.getAuditStatus() == 0) {
                return Result.error("商户账号正在审核中");
            }
            if (mi != null && mi.getAuditStatus() == 2) {
                return Result.error("商户入驻申请未通过");
            }
        }
        String token = jwtUtils.generateToken(user.getId(), user.getUsername(), user.getRole());
        Map<String, Object> data = new HashMap<>();
        data.put("token", token);
        data.put("userId", user.getId());
        data.put("username", user.getUsername());
        data.put("nickname", user.getNickname());
        data.put("avatar", user.getAvatar());
        data.put("role", user.getRole());
        return Result.success("登录成功", data);
    }

    @PostMapping("/register")
    public Result<Void> register(@RequestBody RegisterDTO dto) {
        if (sysUserMapper.selectByUsername(dto.getUsername()) != null) {
            return Result.error("用户名已存在");
        }
        SysUser user = new SysUser();
        user.setUsername(dto.getUsername());
        user.setPassword(passwordEncoder.encode(dto.getPassword()));
        user.setNickname(dto.getNickname() != null ? dto.getNickname() : dto.getUsername());
        user.setPhone(dto.getPhone());
        user.setEmail(dto.getEmail());
        user.setRole(0);
        user.setStatus(1);
        sysUserMapper.insert(user);
        return Result.success();
    }

    @PostMapping("/merchant/register")
    public Result<Void> merchantRegister(@RequestBody RegisterDTO dto) {
        if (sysUserMapper.selectByUsername(dto.getUsername()) != null) {
            return Result.error("用户名已存在");
        }
        SysUser user = new SysUser();
        user.setUsername(dto.getUsername());
        user.setPassword(passwordEncoder.encode(dto.getPassword()));
        user.setNickname(dto.getNickname() != null ? dto.getNickname() : dto.getShopName());
        user.setPhone(dto.getPhone());
        user.setRole(1);
        user.setStatus(1);
        sysUserMapper.insert(user);

        MerchantInfo mi = new MerchantInfo();
        mi.setUserId(user.getId());
        mi.setShopName(dto.getShopName());
        mi.setShopDesc(dto.getShopDesc());
        mi.setAuditStatus(0);
        merchantInfoMapper.insert(mi);
        return Result.success();
    }
}
