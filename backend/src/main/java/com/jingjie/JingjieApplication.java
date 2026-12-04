package com.jingjie;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
@MapperScan("com.jingjie.mapper")
public class JingjieApplication {
    public static void main(String[] args) {
        SpringApplication.run(JingjieApplication.class, args);
        System.out.println("========================================");
        System.out.println("  镜界摄影器材销售网站后端启动成功!");
        System.out.println("  访问地址: http://localhost:8080");
        System.out.println("========================================");
    }
}
