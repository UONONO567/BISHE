package com.jingjie.config;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.jingjie.entity.SysUser;
import com.jingjie.mapper.SysUserMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

/**
 * 启动时确保默认账号密码正确（123456）
 */
@Slf4j
@Component
public class DataInitializer implements CommandLineRunner {

    @Autowired
    private SysUserMapper sysUserMapper;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Override
    public void run(String... args) {
        String[] defaultUsers = {"admin", "buyer", "merchant"};
        String encodedPwd = passwordEncoder.encode("123456");
        for (String username : defaultUsers) {
            SysUser user = sysUserMapper.selectOne(new QueryWrapper<SysUser>().eq("username", username));
            if (user != null) {
                user.setPassword(encodedPwd);
                sysUserMapper.updateById(user);
                log.info("已重置默认账号 [{}] 的密码为 123456", username);
            }
        }
        log.info("默认账号初始化完成");
    }
}
