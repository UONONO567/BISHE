-- ============================================================
-- 镜界摄影器材销售网站 
-- 数据库: MySQL 8.0+
-- ============================================================

CREATE DATABASE IF NOT EXISTS jingjie_camera DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE jingjie_camera;
SET FOREIGN_KEY_CHECKS = 0;

-- -----------------------------------------------------------
-- 1. 用户表（买家/商户/管理员统一表，用 role 区分）
-- -----------------------------------------------------------
DROP TABLE IF EXISTS sys_user;
CREATE TABLE sys_user (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '用户ID',
    username    VARCHAR(50)  NOT NULL UNIQUE COMMENT '用户名',
    password    VARCHAR(100) NOT NULL COMMENT '密码（BCrypt加密）',
    nickname    VARCHAR(50)  DEFAULT NULL COMMENT '昵称',
    email       VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
    phone       VARCHAR(20)  DEFAULT NULL COMMENT '手机号',
    avatar      VARCHAR(255) DEFAULT NULL COMMENT '头像URL',
    role        TINYINT      NOT NULL DEFAULT 0 COMMENT '角色：0买家 1商户 2管理员',
    status      TINYINT      NOT NULL DEFAULT 1 COMMENT '状态：0禁用 1正常',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统用户表';

-- -----------------------------------------------------------
-- 2. 商户信息表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS merchant_info;
CREATE TABLE merchant_info (
    id           BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    user_id      BIGINT       NOT NULL COMMENT '关联sys_user.id',
    shop_name    VARCHAR(100) NOT NULL COMMENT '店铺名称',
    shop_desc    VARCHAR(500) DEFAULT NULL COMMENT '店铺简介',
    shop_logo    VARCHAR(255) DEFAULT NULL COMMENT '店铺Logo',
    audit_status TINYINT      NOT NULL DEFAULT 0 COMMENT '审核状态：0待审核 1通过 2拒绝',
    create_time  DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time  DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (user_id) REFERENCES sys_user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商户信息表';

-- -----------------------------------------------------------
-- 3. 收货地址表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS address;
CREATE TABLE address (
    id           BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '地址ID',
    user_id      BIGINT       NOT NULL COMMENT '用户ID',
    receiver     VARCHAR(50)  NOT NULL COMMENT '收货人',
    phone        VARCHAR(20)  NOT NULL COMMENT '联系电话',
    province     VARCHAR(50)  DEFAULT NULL COMMENT '省',
    city         VARCHAR(50)  DEFAULT NULL COMMENT '市',
    district     VARCHAR(50)  DEFAULT NULL COMMENT '区',
    detail       VARCHAR(255) NOT NULL COMMENT '详细地址',
    is_default   TINYINT      DEFAULT 0 COMMENT '是否默认：0否 1是',
    create_time  DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    FOREIGN KEY (user_id) REFERENCES sys_user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='收货地址表';

-- -----------------------------------------------------------
-- 4. 商品分类表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS category;
CREATE TABLE category (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '分类ID',
    name        VARCHAR(50)  NOT NULL COMMENT '分类名称',
    icon        VARCHAR(255) DEFAULT NULL COMMENT '分类图标',
    sort_order  INT          DEFAULT 0 COMMENT '排序',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品分类表';

-- -----------------------------------------------------------
-- 5. 商品表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS product;
CREATE TABLE product (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '商品ID',
    merchant_id   BIGINT       NOT NULL COMMENT '商户用户ID',
    category_id   BIGINT       DEFAULT NULL COMMENT '分类ID',
    name          VARCHAR(200) NOT NULL COMMENT '商品名称',
    brand         VARCHAR(100) DEFAULT NULL COMMENT '品牌',
    model         VARCHAR(100) DEFAULT NULL COMMENT '型号',
    description   TEXT         DEFAULT NULL COMMENT '商品描述',
    price         DECIMAL(10,2) NOT NULL COMMENT '价格',
    original_price DECIMAL(10,2) DEFAULT NULL COMMENT '原价',
    stock         INT          NOT NULL DEFAULT 0 COMMENT '库存',
    main_image    VARCHAR(255) DEFAULT NULL COMMENT '主图URL',
    images        TEXT         DEFAULT NULL COMMENT '图片列表（JSON数组）',
    specs         TEXT         DEFAULT NULL COMMENT '规格参数（JSON）',
    status        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态：0下架 1上架',
    sales         INT          DEFAULT 0 COMMENT '销量',
    create_time   DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time   DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (merchant_id) REFERENCES sys_user(id),
    FOREIGN KEY (category_id) REFERENCES category(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品表';

-- -----------------------------------------------------------
-- 6. 购物车表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS cart;
CREATE TABLE cart (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '购物车ID',
    user_id     BIGINT NOT NULL COMMENT '用户ID',
    product_id  BIGINT NOT NULL COMMENT '商品ID',
    quantity    INT    NOT NULL DEFAULT 1 COMMENT '数量',
    selected    TINYINT DEFAULT 1 COMMENT '是否选中：0否 1是',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (user_id) REFERENCES sys_user(id),
    FOREIGN KEY (product_id) REFERENCES product(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='购物车表';

-- -----------------------------------------------------------
-- 7. 订单表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '订单ID',
    order_no      VARCHAR(32)  NOT NULL UNIQUE COMMENT '订单编号',
    user_id       BIGINT       NOT NULL COMMENT '买家ID',
    merchant_id   BIGINT       NOT NULL COMMENT '商户ID',
    total_amount  DECIMAL(10,2) NOT NULL COMMENT '订单总金额',
    status        TINYINT      NOT NULL DEFAULT 0 COMMENT '状态：0待付款 1待发货 2待收货 3已完成 4已取消 5退货中 6已退货',
    address_id    BIGINT       DEFAULT NULL COMMENT '收货地址ID',
    receiver      VARCHAR(50)  DEFAULT NULL COMMENT '收货人快照',
    phone         VARCHAR(20)  DEFAULT NULL COMMENT '电话快照',
    address_detail VARCHAR(255) DEFAULT NULL COMMENT '地址快照',
    pay_time      DATETIME     DEFAULT NULL COMMENT '支付时间',
    ship_time     DATETIME     DEFAULT NULL COMMENT '发货时间',
    receive_time  DATETIME     DEFAULT NULL COMMENT '收货时间',
    remark        VARCHAR(255) DEFAULT NULL COMMENT '订单备注',
    create_time   DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time   DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (user_id) REFERENCES sys_user(id),
    FOREIGN KEY (merchant_id) REFERENCES sys_user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单表';

-- -----------------------------------------------------------
-- 8. 订单明细表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS order_item;
CREATE TABLE order_item (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '明细ID',
    order_id    BIGINT        NOT NULL COMMENT '订单ID',
    product_id  BIGINT        NOT NULL COMMENT '商品ID',
    product_name VARCHAR(200) DEFAULT NULL COMMENT '商品名称快照',
    product_image VARCHAR(255) DEFAULT NULL COMMENT '商品图片快照',
    price       DECIMAL(10,2) NOT NULL COMMENT '单价快照',
    quantity    INT           NOT NULL COMMENT '数量',
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES product(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单明细表';

-- -----------------------------------------------------------
-- 9. 商品评价表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS review;
CREATE TABLE review (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '评价ID',
    order_id    BIGINT       NOT NULL COMMENT '订单ID',
    product_id  BIGINT       NOT NULL COMMENT '商品ID',
    user_id     BIGINT       NOT NULL COMMENT '用户ID',
    merchant_id BIGINT       NOT NULL COMMENT '商户ID',
    rating      TINYINT      NOT NULL DEFAULT 5 COMMENT '评分1-5',
    content     VARCHAR(500) DEFAULT NULL COMMENT '评价内容',
    reply       VARCHAR(500) DEFAULT NULL COMMENT '商户回复',
    reply_time  DATETIME     DEFAULT NULL COMMENT '回复时间',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES product(id),
    FOREIGN KEY (user_id) REFERENCES sys_user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品评价表';

-- -----------------------------------------------------------
-- 10. 退货申请表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS return_request;
CREATE TABLE return_request (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '退货ID',
    order_id    BIGINT       NOT NULL COMMENT '订单ID',
    user_id     BIGINT       NOT NULL COMMENT '用户ID',
    reason      VARCHAR(500) NOT NULL COMMENT '退货原因',
    status      TINYINT      NOT NULL DEFAULT 0 COMMENT '状态：0待处理 1同意 2拒绝',
    handle_remark VARCHAR(500) DEFAULT NULL COMMENT '处理备注',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '申请时间',
    handle_time DATETIME     DEFAULT NULL COMMENT '处理时间',
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (user_id) REFERENCES sys_user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='退货申请表';

-- -----------------------------------------------------------
-- 11. 留言反馈表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS message;
CREATE TABLE message (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '留言ID',
    user_id     BIGINT       NOT NULL COMMENT '用户ID',
    content     VARCHAR(500) NOT NULL COMMENT '留言内容',
    reply       VARCHAR(500) DEFAULT NULL COMMENT '管理员回复',
    reply_time  DATETIME     DEFAULT NULL COMMENT '回复时间',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    FOREIGN KEY (user_id) REFERENCES sys_user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='留言反馈表';

-- -----------------------------------------------------------
-- 12. 轮播图表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS carousel;
CREATE TABLE carousel (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '轮播图ID',
    title       VARCHAR(100) DEFAULT NULL COMMENT '标题',
    image_url   VARCHAR(255) NOT NULL COMMENT '图片URL',
    link_url    VARCHAR(255) DEFAULT NULL COMMENT '跳转链接',
    sort_order  INT          DEFAULT 0 COMMENT '排序（越小越靠前）',
    status      TINYINT      DEFAULT 1 COMMENT '状态：0禁用 1启用',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='轮播图表';

-- -----------------------------------------------------------
-- 13. 公告表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS announcement;
CREATE TABLE announcement (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '公告ID',
    title       VARCHAR(200) NOT NULL COMMENT '标题',
    content     TEXT         NOT NULL COMMENT '内容',
    is_top      TINYINT      DEFAULT 0 COMMENT '是否置顶：0否 1是',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='公告表';

-- ============================================================
-- 初始化数据
-- ============================================================

-- 管理员账号: admin / 123456 (密码已BCrypt加密)
INSERT INTO sys_user (username, password, nickname, role, status) VALUES
('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iAt6Z5EH', '系统管理员', 2, 1);

-- 测试买家: buyer / 123456
INSERT INTO sys_user (username, password, nickname, email, phone, role, status) VALUES
('buyer', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iAt6Z5EH', '摄影小白', 'buyer@test.com', '13800138001', 0, 1);

-- 测试商户: merchant / 123456
INSERT INTO sys_user (username, password, nickname, phone, role, status) VALUES
('merchant', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iAt6Z5EH', '镜界官方店', '13900139001', 1, 1);

INSERT INTO merchant_info (user_id, shop_name, shop_desc, audit_status) VALUES
(3, '镜界摄影器材官方店', '专业摄影器材销售，正品保障，全国联保', 1);

-- 商品分类
INSERT INTO category (name, sort_order) VALUES
('单反相机', 1),
('微单相机', 2),
('镜头', 3),
('三脚架', 4),
('摄影配件', 5),
('闪光灯', 6),
('无人机', 7),
('运动相机', 8),
('云台稳定器', 9),
('相机包', 10),
('滤镜', 11),
('电池电源', 12),
('存储卡', 13),
('麦克风音频', 14),
('LED补光灯', 15),
('背带快挂', 16),
('清洁养护', 17),
('监视器', 18),
('兔笼配件', 19);

-- 商品数据
INSERT INTO product (merchant_id, category_id, name, brand, model, description, price, original_price, stock, main_image, specs, status, sales) VALUES
(3, 1, 'Canon EOS 5D Mark IV 单反相机', 'Canon', 'EOS 5D Mark IV', '全画幅数码单反相机，3040万像素，4K视频拍摄，双核CMOS AF', 15999.00, 18999.00, 50, 'https://aka.doubaocdn.com/s/aE5aj5aVvv', '{"sensor":"全画幅CMOS","pixels":"3040万","video":"4K","weight":"800g"}', 1, 128),
(3, 2, 'Sony A7M4 全画幅微单相机', 'Sony', 'ILCE-7M4', '3300万像素全画幅微单，4K 60p视频，实时眼部对焦', 16999.00, 19999.00, 30, 'https://aka.doubaocdn.com/s/Atv7kHgxCU', '{"sensor":"全画幅CMOS","pixels":"3300万","video":"4K 60p","weight":"658g"}', 1, 256),
(3, 1, 'Nikon D850 单反相机', 'Nikon', 'D850', '4575万像素全画幅单反，8K延时摄影，153点对焦', 18999.00, 21999.00, 20, 'https://aka.doubaocdn.com/s/5koNPK5xfo', '{"sensor":"全画幅CMOS","pixels":"4575万","video":"4K","weight":"1005g"}', 1, 89),
(3, 2, 'Fujifilm X-T5 微单相机', 'Fujifilm', 'X-T5', '4020万像素APS-C画幅，6.2K视频，复古外观', 11999.00, 13999.00, 40, 'https://aka.doubaocdn.com/s/8msuFztN7U', '{"sensor":"APS-C CMOS","pixels":"4020万","video":"6.2K","weight":"557g"}', 1, 167),
(3, 3, 'Canon RF 24-70mm F2.8 L IS USM', 'Canon', 'RF 24-70mm F2.8', '大三元标准变焦镜头，恒定F2.8光圈，光学防抖', 14999.00, 16999.00, 25, 'https://aka.doubaocdn.com/s/9hCtAUNkXh', '{"focal":"24-70mm","aperture":"F2.8","mount":"RF","weight":"900g"}', 1, 95),
(3, 3, 'Sony FE 50mm F1.4 GM', 'Sony', 'SEL50F14GM', 'G大师定焦镜头，F1.4大光圈，人像利器', 9599.00, 10999.00, 35, 'https://aka.doubaocdn.com/s/1i0SMaOqZX', '{"focal":"50mm","aperture":"F1.4","mount":"E","weight":"516g"}', 1, 143),
(3, 4, 'Manfrotto MT055CXPRO3 三脚架', 'Manfrotto', 'MT055CXPRO3', '碳纤维三脚架，承重9kg，中轴横置', 2399.00, 2999.00, 60, 'https://aka.doubaocdn.com/s/8YHZfiVfju', '{"material":"碳纤维","max_load":"9kg","height":"170cm","weight":"2kg"}', 1, 78),
(3, 5, 'SanDisk 128GB SD卡 高速版', 'SanDisk', 'SDSDXVA-128G', 'UHS-I V30 读取速度200MB/s，4K视频录制', 199.00, 299.00, 200, 'https://aka.doubaocdn.com/s/TuYerUM0gs', '{"capacity":"128GB","speed":"200MB/s","type":"SDXC","class":"V30"}', 1, 520),
(3, 6, 'Godox V1 闪光灯', 'Godox', 'V1-C', '圆头机顶闪光灯，TTL自动测光，锂电供电', 899.00, 1099.00, 45, 'https://aka.doubaocdn.com/s/IUXKbKPnOq', '{"guide_no":"76","battery":"锂电池","recycle":"1.5s","weight":"520g"}', 1, 203),
(3, 2, 'Panasonic S5M2 全画幅微单', 'Panasonic', 'DC-S5M2', '2420万像素，相位混合对焦，4K 60p 10bit', 11999.00, 14999.00, 15, 'https://aka.doubaocdn.com/s/BCUNSIctyR', '{"sensor":"全画幅CMOS","pixels":"2420万","video":"4K 60p","weight":"740g"}', 1, 67),
(3, 2, 'Canon EOS R6 Mark II 微单相机', 'Canon', 'EOS R6 Mark II', '2420万像素全画幅，4K 60p视频，第二代全像素双核CMOS AF', 13999.00, 16999.00, 35, 'https://aka.doubaocdn.com/s/lzJ8fChCIa', '{"sensor":"全画幅CMOS","pixels":"2420万","video":"4K 60p","weight":"670g"}', 1, 198),
(3, 2, 'Canon EOS R5 微单相机', 'Canon', 'EOS R5', '4500万像素全画幅，8K RAW视频，机身五轴防抖', 24999.00, 28999.00, 18, 'https://aka.doubaocdn.com/s/ldCyeBUwH6', '{"sensor":"全画幅CMOS","pixels":"4500万","video":"8K RAW","weight":"738g"}', 1, 87),
(3, 2, 'Nikon Z8 全画幅微单', 'Nikon', 'Z8', '4571万像素全画幅，8K视频，EXPEED 7处理器', 27999.00, 31999.00, 12, 'https://aka.doubaocdn.com/s/WPCz4goMCS', '{"sensor":"全画幅CMOS","pixels":"4571万","video":"8K","weight":"910g"}', 1, 76),
(3, 2, 'Nikon Zf 复古全画幅微单', 'Nikon', 'Zf', '2450万像素全画幅，复古金属机身，EXPEED 7处理器', 14999.00, 16999.00, 22, 'https://aka.doubaocdn.com/s/UPLMGQxVoj', '{"sensor":"全画幅CMOS","pixels":"2450万","video":"4K 30p","weight":"710g"}', 1, 134),
(3, 2, 'Sony A7C II 全画幅微单', 'Sony', 'ILCE-7CM2', '3300万像素全画幅，紧凑轻便机身，AI对焦芯片', 13999.00, 15999.00, 28, 'https://aka.doubaocdn.com/s/QZtj6NnNcH', '{"sensor":"全画幅CMOS","pixels":"3300万","video":"4K 60p","weight":"514g"}', 1, 156),
(3, 2, 'Sony ZV-E10 Vlog微单相机', 'Sony', 'ZV-E10', '2420万像素APS-C，专为Vlog设计，侧翻屏，产品展示对焦', 5299.00, 5999.00, 45, 'https://aka.doubaocdn.com/s/Muy0WjLmoh', '{"sensor":"APS-C CMOS","pixels":"2420万","video":"4K 30p","weight":"343g"}', 1, 312),
(3, 1, 'Canon EOS 90D 单反相机', 'Canon', 'EOS 90D', '3250万像素APS-C，4K无裁切视频，10张/秒连拍', 7999.00, 9499.00, 30, 'https://aka.doubaocdn.com/s/zluUa6oIue', '{"sensor":"APS-C CMOS","pixels":"3250万","video":"4K","weight":"701g"}', 1, 145),
(3, 1, 'Nikon D7500 单反相机', 'Nikon', 'D7500', '2088万像素APS-C，4K视频，EXPEED 5处理器', 5999.00, 7299.00, 25, 'https://aka.doubaocdn.com/s/yTVlwiifYL', '{"sensor":"APS-C CMOS","pixels":"2088万","video":"4K 30p","weight":"720g"}', 1, 98),
(3, 2, 'Fujifilm X100V 便携相机', 'Fujifilm', 'X100V', '2610万像素APS-C，23mm F2定焦镜头，混合取景器，复古旁轴造型', 9999.00, 10999.00, 20, 'https://aka.doubaocdn.com/s/GFdtYiNLxt', '{"sensor":"APS-C CMOS","pixels":"2610万","video":"4K","weight":"478g"}', 1, 267),
(3, 3, 'Sigma 24-70mm F2.8 DG DN Art', 'Sigma', '24-70mm F2.8 DG DN', 'Art系列标准变焦，恒定F2.8，高分辨率光学设计', 6999.00, 8499.00, 32, 'https://aka.doubaocdn.com/s/ky0LJTw6YG', '{"focal":"24-70mm","aperture":"F2.8","mount":"E/L","weight":"830g"}', 1, 178),
(3, 3, 'Tamron 70-180mm F2.8 Di III VXD', 'Tamron', '70-180mm F2.8', '轻便长焦变焦，恒定F2.8，VXD线性马达', 5999.00, 7299.00, 28, 'https://aka.doubaocdn.com/s/TIUHuVgqao', '{"focal":"70-180mm","aperture":"F2.8","mount":"E","weight":"815g"}', 1, 123),
(3, 3, 'Sony FE 24-70mm F2.8 GM II', 'Sony', 'SEL2470GM2', 'G大师二代标准变焦，轻量化设计，XD线性马达', 16999.00, 19999.00, 15, 'https://aka.doubaocdn.com/s/06XBjuZI9w', '{"focal":"24-70mm","aperture":"F2.8","mount":"E","weight":"695g"}', 1, 89),
(3, 3, 'Nikon NIKKOR Z 85mm F1.8 S', 'Nikon', 'Z 85mm F1.8 S', 'S-Line人像定焦，F1.8大光圈，纳米结晶涂层', 5999.00, 6999.00, 30, 'https://aka.doubaocdn.com/s/TEzlUxEug6', '{"focal":"85mm","aperture":"F1.8","mount":"Z","weight":"470g"}', 1, 167),
(3, 3, 'Canon EF 50mm F1.8 STM 小痰盂', 'Canon', 'EF 50mm F1.8 STM', '高性价比人像定焦，STM步进马达，轻便小巧', 899.00, 1099.00, 80, 'https://aka.doubaocdn.com/s/JKTn2bC7BH', '{"focal":"50mm","aperture":"F1.8","mount":"EF","weight":"160g"}', 1, 445),
(3, 3, 'Canon RF 70-200mm F2.8 L IS USM', 'Canon', 'RF 70-200mm F2.8', '大三元长焦变焦，恒定F2.8，五级防抖，轻量化设计', 17999.00, 20999.00, 12, 'https://aka.doubaocdn.com/s/S3De4j58Xo', '{"focal":"70-200mm","aperture":"F2.8","mount":"RF","weight":"1070g"}', 1, 76),
(3, 4, 'Gitzo GT1545T 旅行者三脚架', 'Gitzo', 'GT1545T', '碳纤维旅行三脚架，反折收纳，承重10kg', 4599.00, 5499.00, 20, 'https://aka.doubaocdn.com/s/34Kted4sJ2', '{"material":"碳纤维","max_load":"10kg","height":"159cm","weight":"1.55kg"}', 1, 56),
(3, 4, 'JOBY GorillaPod 5K 八爪鱼三脚架', 'JOBY', 'GorillaPod 5K', '柔性脚架，可缠绕固定，承重5kg，配球形云台', 699.00, 899.00, 65, 'https://aka.doubaocdn.com/s/YnSiRue8gy', '{"material":"铝合金","max_load":"5kg","height":"30cm","weight":"740g"}', 1, 289),
(3, 6, 'Profoto B10 Plus 外拍闪光灯', 'Profoto', 'B10 Plus', '专业外拍灯，500Ws功率，TTL/HSS，可接柔光箱', 12999.00, 14999.00, 8, 'https://aka.doubaocdn.com/s/GVG1JRvB9V', '{"power":"500Ws","battery":"锂电池","recycle":"0.05-1s","weight":"1.9kg"}', 1, 34),
(3, 6, 'Godox AD200Pro 口袋外拍灯', 'Godox', 'AD200Pro', '200Ws便携外拍灯，双头可换，TTL/HSS，锂电供电', 1899.00, 2299.00, 40, 'https://aka.doubaocdn.com/s/M9uCpAzluV', '{"power":"200Ws","battery":"2900mAh","recycle":"0.01-1.8s","weight":"590g"}', 1, 178),
(3, 5, 'SanDisk Extreme Pro 64GB SD卡', 'SanDisk', 'SDSDXXU-064G', 'UHS-I U3 V30，读取200MB/s，4K视频专业之选', 129.00, 199.00, 300, '/uploads/products/sandisk-64gb.webp', '{"capacity":"64GB","speed":"200MB/s","type":"SDXC","class":"V30"}', 1, 678),
(3, 10, 'Peak Design Everyday Backpack 30L', 'Peak Design', 'BEDB-30', '多功能摄影双肩包，30L容量，侧边快取，防泼水', 1999.00, 2399.00, 35, 'https://aka.doubaocdn.com/s/qO6lvrUnTE', '{"capacity":"30L","laptop":"15寸","material":"400D尼龙","weight":"1.85kg"}', 1, 234),
(3, 10, 'Lowepro ProTactic 450 AW II 摄影包', 'Lowepro', 'ProTactic 450 AW II', '专业战术双肩包，模块化设计，全天候防雨罩', 1599.00, 1999.00, 28, 'https://aka.doubaocdn.com/s/WZigqC2DdG', '{"capacity":"40L","laptop":"15寸","material":"尼龙","weight":"2.2kg"}', 1, 167),
(3, 12, 'Canon LP-E6NH 原装电池', 'Canon', 'LP-E6NH', '2130mAh大容量锂电池，兼容R5/R6/5D4/6D2等', 599.00, 699.00, 100, 'https://aka.doubaocdn.com/s/8c9OcOyN0M', '{"capacity":"2130mAh","voltage":"7.2V","type":"锂电池","compatible":"R5/R6/5D4/6D2"}', 1, 356),
(3, 11, 'B+W 77mm XS-PRO UV 滤镜', 'B+W', 'XS-PRO MRC nano 77mm', '德国原装，多层纳米镀膜，超薄镜框，保护镜头', 399.00, 549.00, 80, 'https://aka.doubaocdn.com/s/lvMRYrkVK9', '{"size":"77mm","type":"UV","coating":"MRC nano","frame":"超薄黄铜"}', 1, 412),
(3, 9, 'DJI RS3 相机稳定器', 'DJI', 'RS3', '三轴云台稳定器，承重3kg，1.8英寸触摸屏，蓝牙快门', 2999.00, 3499.00, 30, 'https://aka.doubaocdn.com/s/lwgFZ35ZeX', '{"payload":"3kg","battery":"12小时","weight":"1.3kg","axis":"三轴"}', 1, 198),
(3, 7, 'DJI Mini 4 Pro 航拍无人机', 'DJI', 'Mini 4 Pro', '249g轻量化，4K/100fps HDR视频，全向避障，竖拍模式', 4799.00, 5499.00, 25, 'https://aka.doubaocdn.com/s/MFwbPE5TCH', '{"weight":"249g","camera":"4K/100fps","battery":"34分钟","sensor":"1/1.3英寸CMOS"}', 1, 287),
(3, 8, 'GoPro HERO12 Black 运动相机', 'GoPro', 'HERO12 Black', '5.3K60视频，HyperSmooth 6.0防抖，防水10米，HDR', 2499.00, 2999.00, 40, 'https://aka.doubaocdn.com/s/mUbLNE1w6D', '{"video":"5.3K60","photo":"27MP","waterproof":"10m","weight":"154g"}', 1, 345),
-- ===== 新增100个商品 =====
(3, 2, 'Canon EOS R7 微单相机', 'Canon', 'EOS R7', '3250万像素APS-C画幅，7级机身防抖，4K60p视频，高速连拍', 8999.00, 10499.00, 35, 'https://aka.doubaocdn.com/s/xF8uB9PJco', '{"sensor":"APS-C CMOS","pixels":"3250万","video":"4K 60p","weight":"612g"}', 1, 156),
(3, 2, 'Canon EOS R10 微单相机', 'Canon', 'EOS R10', '2420万像素APS-C，轻量机身，4K60p视频，适合入门用户', 6499.00, 7499.00, 42, 'https://aka.doubaocdn.com/s/gjOFwcQQ8H', '{"sensor":"APS-C CMOS","pixels":"2420万","video":"4K 60p","weight":"429g"}', 1, 203),
(3, 2, 'Canon EOS R8 全画幅微单', 'Canon', 'EOS R8', '2420万像素全画幅，4K60p 10bit视频，轻量全画幅之选', 11999.00, 13999.00, 28, 'https://aka.doubaocdn.com/s/PtmObCPSpH', '{"sensor":"全画幅CMOS","pixels":"2420万","video":"4K 60p","weight":"461g"}', 1, 178),
(3, 2, 'Nikon Z5 全画幅微单', 'Nikon', 'Z5', '2432万像素全画幅，五轴防抖，双卡槽，高性价比入门全幅', 7999.00, 9499.00, 33, 'https://aka.doubaocdn.com/s/bCzUp9ncYJ', '{"sensor":"全画幅CMOS","pixels":"2432万","video":"4K 30p","weight":"675g"}', 1, 245),
(3, 2, 'Nikon Z6 III 全画幅微单', 'Nikon', 'Z6 III', '2450万像素部分堆栈式传感器，6K内录RAW视频，120fps预拍摄', 16999.00, 19999.00, 18, 'https://aka.doubaocdn.com/s/pEeaC64VQM', '{"sensor":"全画幅部分堆栈CMOS","pixels":"2450万","video":"6K RAW","weight":"760g"}', 1, 89),
(3, 2, 'Nikon Z7 II 全画幅微单', 'Nikon', 'Z7 II', '4575万像素全画幅，双EXPEED 6处理器，4K60p视频', 18999.00, 21999.00, 15, 'https://aka.doubaocdn.com/s/B7IG2uzWix', '{"sensor":"全画幅CMOS","pixels":"4575万","video":"4K 60p","weight":"705g"}', 1, 67),
(3, 2, 'Sony A7R V 全画幅微单', 'Sony', 'ILCE-7RM5', '6100万像素全画幅，AI处理单元，8K视频，高分辨率旗舰', 25999.00, 29999.00, 12, 'https://aka.doubaocdn.com/s/HeJe9mffeG', '{"sensor":"全画幅CMOS","pixels":"6100万","video":"8K","weight":"723g"}', 1, 98),
(3, 2, 'Sony A9 III 全画幅微单', 'Sony', 'ILCE-9M3', '全球首款全画幅全局快门微单，120fps无黑屏连拍，1/80000s闪光同步', 42999.00, 47999.00, 8, 'https://aka.doubaocdn.com/s/gGoPVRGkkO', '{"sensor":"全画幅全局快门CMOS","pixels":"2460万","video":"4K 120p","weight":"703g"}', 1, 34),
(3, 2, 'Sony A6700 APS-C微单', 'Sony', 'ILCE-6700', '2600万像素APS-C，AI对焦芯片，4K120p视频，紧凑旗舰', 9999.00, 11499.00, 30, 'https://aka.doubaocdn.com/s/mVzRADJrV6', '{"sensor":"APS-C CMOS","pixels":"2600万","video":"4K 120p","weight":"493g"}', 1, 187),
(3, 2, 'Fujifilm X-S20 微单相机', 'Fujifilm', 'X-S20', '2610万像素APS-C，6.2K视频，深握柄设计，Vlog摄影两相宜', 8999.00, 10499.00, 25, 'https://aka.doubaocdn.com/s/ZdE2OgqLI2', '{"sensor":"APS-C CMOS","pixels":"2610万","video":"6.2K","weight":"491g"}', 1, 145),
(3, 2, 'Fujifilm X-T50 微单相机', 'Fujifilm', 'X-T50', '4020万像素X-Trans CMOS 5 HR，胶片模拟拨盘，复古轻便', 9999.00, 11499.00, 22, 'https://aka.doubaocdn.com/s/krUHOhRwdK', '{"sensor":"APS-C X-Trans","pixels":"4020万","video":"6.2K","weight":"438g"}', 1, 112),
(3, 2, 'OM System OM-5 微单相机', 'OM System', 'OM-5', '2000万像素M4/3，IP53防尘防水，计算摄影功能，轻便旅行', 8499.00, 9999.00, 20, 'https://aka.doubaocdn.com/s/swjZWf0AAz', '{"sensor":"M4/3 Live MOS","pixels":"2000万","video":"4K 30p","weight":"414g"}', 1, 78),
(3, 2, 'Canon EOS R50 微单相机', 'Canon', 'EOS R50', '2420万像素APS-C，白色时尚机身，6K超采样4K，入门首选', 5499.00, 6499.00, 45, 'https://aka.doubaocdn.com/s/CVPVq57zqR', '{"sensor":"APS-C CMOS","pixels":"2420万","video":"4K 30p","weight":"376g"}', 1, 267),
(3, 2, 'Nikon Z30 Vlog微单', 'Nikon', 'Z30', '2088万像素APS-C，无EVF轻便设计，4K视频，Vlog专用', 5299.00, 6299.00, 38, 'https://aka.doubaocdn.com/s/RQ6EzgKZb2', '{"sensor":"APS-C CMOS","pixels":"2088万","video":"4K 30p","weight":"405g"}', 1, 198),
(3, 2, 'Nikon Zfc 复古微单', 'Nikon', 'Zfc', '2088万像素APS-C，复古银黑外观，翻转触摸屏，颜值与性能并存', 6999.00, 7999.00, 30, 'https://aka.doubaocdn.com/s/MKbcLI0mGE', '{"sensor":"APS-C CMOS","pixels":"2088万","video":"4K 30p","weight":"445g"}', 1, 234),
(3, 2, 'Sony ZV-1F Vlog相机', 'Sony', 'ZV-1F', '2010万像素1英寸传感器，20mm F2.0定焦，美肤模式，Vlog入门', 3999.00, 4699.00, 50, 'https://aka.doubaocdn.com/s/I2hZtphfJp', '{"sensor":"1英寸CMOS","pixels":"2010万","video":"4K 30p","weight":"256g"}', 1, 312),
(3, 2, 'Fujifilm X100VI 便携相机', 'Fujifilm', 'X100VI', '4020万像素APS-C，35mm F2定焦，六代经典，REALA ACE胶片模拟', 11999.00, 13499.00, 15, 'https://aka.doubaocdn.com/s/7VEVbPUSSy', '{"sensor":"APS-C X-Trans","pixels":"4020万","video":"6.2K","weight":"521g"}', 1, 156),
(3, 2, 'Sony FX30 电影摄影机', 'Sony', 'ILME-FX30', 'Super 35mm电影摄影机，4K120p，S-Cinetone，XLR音频接口', 10999.00, 12999.00, 18, 'https://aka.doubaocdn.com/s/mKZ43yl6Cd', '{"sensor":"Super 35mm","pixels":"2600万","video":"4K 120p","weight":"646g"}', 1, 87),
(3, 2, 'Panasonic S5IIX 全画幅微单', 'Panasonic', 'DC-S5M2X', '2420万像素全画幅，相位混合对焦，6K视频，All-Intra录制', 13999.00, 16499.00, 16, 'https://aka.doubaocdn.com/s/A2GY9H9GrY', '{"sensor":"全画幅CMOS","pixels":"2420万","video":"6K","weight":"740g"}', 1, 76),
(3, 2, 'Leica Q3 全画幅便携相机', 'Leica', 'Q3', '6000万像素全画幅，28mm F1.7 Summilux定焦，8K视频，德国制造', 42999.00, 47999.00, 6, 'https://aka.doubaocdn.com/s/yZIxKUjWow', '{"sensor":"全画幅CMOS","pixels":"6000万","video":"8K","weight":"743g"}', 1, 23),
(3, 3, 'Canon RF 50mm F1.2 L USM', 'Canon', 'RF 50mm F1.2 L', '红圈标准定焦，F1.2超大光圈，梦幻虚化，人像夜景利器', 15999.00, 18499.00, 20, 'https://aka.doubaocdn.com/s/CI1LDwNJWV', '{"focal":"50mm","aperture":"F1.2","mount":"RF","weight":"950g"}', 1, 89),
(3, 3, 'Canon RF 85mm F1.2 L USM', 'Canon', 'RF 85mm F1.2 L', '红圈人像镜皇，F1.2超大光圈，极致虚化效果，专业人像首选', 19999.00, 22999.00, 12, 'https://aka.doubaocdn.com/s/jVsD9u2YXG', '{"focal":"85mm","aperture":"F1.2","mount":"RF","weight":"1195g"}', 1, 56),
(3, 3, 'Canon RF 15-35mm F2.8 L IS USM', 'Canon', 'RF 15-35mm F2.8 L', '大三元超广角变焦，恒定F2.8，光学防抖，风光建筑必备', 16999.00, 19499.00, 15, 'https://aka.doubaocdn.com/s/rUAk2JrEwi', '{"focal":"15-35mm","aperture":"F2.8","mount":"RF","weight":"840g"}', 1, 78),
(3, 3, 'Canon RF 35mm F1.8 Macro IS STM', 'Canon', 'RF 35mm F1.8 Macro', '高性价比微距定焦，0.5倍放大率，光学防抖，轻便实用', 2999.00, 3499.00, 45, 'https://aka.doubaocdn.com/s/mj0UdUEUMJ', '{"focal":"35mm","aperture":"F1.8","mount":"RF","weight":"305g"}', 1, 234),
(3, 3, 'Canon RF 100mm F2.8 L Macro IS USM', 'Canon', 'RF 100mm F2.8 L Macro', '红圈百微，1.4倍放大率，SA球差控制，专业微距摄影', 8999.00, 10499.00, 18, 'https://aka.doubaocdn.com/s/EnbQkkUerQ', '{"focal":"100mm","aperture":"F2.8","mount":"RF","weight":"730g"}', 1, 67),
(3, 3, 'Canon RF 24-105mm F4 L IS USM', 'Canon', 'RF 24-105mm F4 L', '红圈标准变焦，F4恒定光圈，五级防抖，一镜走天下', 7999.00, 9499.00, 35, 'https://aka.doubaocdn.com/s/mqtOORnCAA', '{"focal":"24-105mm","aperture":"F4","mount":"RF","weight":"700g"}', 1, 198),
(3, 3, 'Canon RF 24-50mm F4.5-6.3 IS STM', 'Canon', 'RF 24-50mm F4.5-6.3', '轻便标准变焦，STM马达，适合日常挂机旅行', 1999.00, 2499.00, 55, 'https://aka.doubaocdn.com/s/reCQMTemty', '{"focal":"24-50mm","aperture":"F4.5-6.3","mount":"RF","weight":"210g"}', 1, 345),
(3, 3, 'Sony FE 70-200mm F2.8 GM OSS II', 'Sony', 'SEL70200GM2', 'G大师二代长焦变焦，轻量化设计，XD线性马达，专业体育人像', 18999.00, 21999.00, 14, 'https://aka.doubaocdn.com/s/lKUVr2sw0T', '{"focal":"70-200mm","aperture":"F2.8","mount":"E","weight":"1045g"}', 1, 87),
(3, 3, 'Sony FE 85mm F1.4 GM', 'Sony', 'SEL85F14GM', 'G大师人像定焦，F1.4大光圈，XA非球面镜片，锐利虚化兼得', 11999.00, 13999.00, 20, 'https://aka.doubaocdn.com/s/B43XVUcCTV', '{"focal":"85mm","aperture":"F1.4","mount":"E","weight":"820g"}', 1, 134),
(3, 3, 'Sony FE 16-35mm F2.8 GM II', 'Sony', 'SEL1635GM2', 'G大师二代超广角，比上代轻20%，四XD线性马达，风光星空', 16999.00, 19499.00, 16, 'https://aka.doubaocdn.com/s/5GHhv3voSr', '{"focal":"16-35mm","aperture":"F2.8","mount":"E","weight":"682g"}', 1, 76),
(3, 3, 'Sony FE 35mm F1.4 GM', 'Sony', 'SEL35F14GM', 'G大师人文定焦，F1.4大光圈，轻便高画质，街拍纪实', 8999.00, 10499.00, 25, 'https://aka.doubaocdn.com/s/reMbqa9vIu', '{"focal":"35mm","aperture":"F1.4","mount":"E","weight":"524g"}', 1, 156),
(3, 3, 'Sony FE 24mm F1.4 GM', 'Sony', 'SEL24F14GM', 'G大师广角定焦，F1.4大光圈，星空建筑Vlog多用途', 8999.00, 10499.00, 22, 'https://aka.doubaocdn.com/s/fYd1pf6kBN', '{"focal":"24mm","aperture":"F1.4","mount":"E","weight":"445g"}', 1, 112),
(3, 3, 'Sony FE 50mm F1.2 GM', 'Sony', 'SEL50F12GM', 'G大师标准定焦，F1.2超大光圈，极致分辨率与虚化', 14999.00, 17499.00, 12, 'https://aka.doubaocdn.com/s/5OtUEC2hdF', '{"focal":"50mm","aperture":"F1.2","mount":"E","weight":"778g"}', 1, 45),
(3, 3, 'Nikon NIKKOR Z 24-70mm F2.8 S', 'Nikon', 'Z 24-70mm F2.8 S', 'S-Line大三元标准变焦，恒定F2.8，OLED信息屏，专业画质', 13999.00, 16499.00, 18, 'https://aka.doubaocdn.com/s/G3ZV33dLRu', '{"focal":"24-70mm","aperture":"F2.8","mount":"Z","weight":"805g"}', 1, 98),
(3, 3, 'Nikon NIKKOR Z 70-200mm F2.8 VR S', 'Nikon', 'Z 70-200mm F2.8 VR S', 'S-Line大三元长焦，多重对焦系统，VR防抖，体育野生动物', 15999.00, 18499.00, 14, 'https://aka.doubaocdn.com/s/LgrYIq2ORX', '{"focal":"70-200mm","aperture":"F2.8","mount":"Z","weight":"1440g"}', 1, 67),
(3, 3, 'Nikon NIKKOR Z 14-24mm F2.8 S', 'Nikon', 'Z 14-24mm F2.8 S', 'S-Line大三元超广角，世界最轻F2.8超广角变焦，可装滤镜', 14999.00, 17499.00, 12, 'https://aka.doubaocdn.com/s/8zKBwFU4p0', '{"focal":"14-24mm","aperture":"F2.8","mount":"Z","weight":"650g"}', 1, 54),
(3, 3, 'Nikon NIKKOR Z 50mm F1.2 S', 'Nikon', 'Z 50mm F1.2 S', 'S-Line标准定焦，F1.2超大光圈，纳米结晶涂层，极致画质', 12999.00, 14999.00, 10, 'https://aka.doubaocdn.com/s/YLrl97SD88', '{"focal":"50mm","aperture":"F1.2","mount":"Z","weight":"1090g"}', 1, 38),
(3, 3, 'Nikon NIKKOR Z 35mm F1.8 S', 'Nikon', 'Z 35mm F1.8 S', 'S-Line人文定焦，F1.8大光圈，轻便高画质，街拍风光', 4999.00, 5999.00, 30, 'https://aka.doubaocdn.com/s/c1slTWUwzW', '{"focal":"35mm","aperture":"F1.8","mount":"Z","weight":"370g"}', 1, 187),
(3, 3, 'Nikon NIKKOR Z MC 105mm F2.8 VR S Macro', 'Nikon', 'Z MC 105mm F2.8 VR S', 'S-Line专业微距，1:1放大率，VR防抖，微距人像两用', 6999.00, 8499.00, 22, 'https://aka.doubaocdn.com/s/LU9bT0PKT3', '{"focal":"105mm","aperture":"F2.8","mount":"Z","weight":"630g"}', 1, 89),
(3, 3, 'Sigma 35mm F1.4 DG DN Art', 'Sigma', '35mm F1.4 DG DN Art', 'Art系列人文定焦，F1.4大光圈，无反设计，高性价比', 5499.00, 6499.00, 35, 'https://aka.doubaocdn.com/s/MKU83thIax', '{"focal":"35mm","aperture":"F1.4","mount":"E/L","weight":"640g"}', 1, 167),
(3, 3, 'Sigma 85mm F1.4 DG DN Art', 'Sigma', '85mm F1.4 DG DN Art', 'Art系列人像定焦，F1.4大光圈，无反优化设计，锐利画质', 6999.00, 8499.00, 28, 'https://aka.doubaocdn.com/s/XZqqV2q0im', '{"focal":"85mm","aperture":"F1.4","mount":"E/L","weight":"625g"}', 1, 134),
(3, 3, 'Sigma 150-600mm F5-6.3 DG DN OS Sports', 'Sigma', '150-600mm DG DN Sports', 'Sports系列超长焦变焦，OS防抖，打鸟野生动物神器', 8999.00, 10999.00, 15, 'https://aka.doubaocdn.com/s/LLKdlAKKAh', '{"focal":"150-600mm","aperture":"F5-6.3","mount":"E/L","weight":"2100g"}', 1, 78),
(3, 3, 'Tamron 28-75mm F2.8 Di III VXD G2', 'Tamron', '28-75mm F2.8 G2', '二代大光圈标准变焦，VXD线性马达，高性价比F2.8', 5499.00, 6499.00, 40, 'https://aka.doubaocdn.com/s/Bm9a3GvjsA', '{"focal":"28-75mm","aperture":"F2.8","mount":"E","weight":"540g"}', 1, 234),
(3, 3, 'Tamron 35-150mm F2-2.8 Di III VXD', 'Tamron', '35-150mm F2-2.8', '独特大光圈变焦，F2-2.8光圈，VXD马达，人像视频利器', 8999.00, 10499.00, 18, 'https://aka.doubaocdn.com/s/KV9IgW3j62', '{"focal":"35-150mm","aperture":"F2-2.8","mount":"E/Z","weight":"1165g"}', 1, 98),
(3, 3, 'Fujifilm XF 56mm F1.2 R WR', 'Fujifilm', 'XF 56mm F1.2 R WR', 'XF卡口人像镜皇，F1.2大光圈，防尘防滴，APD虚化', 6999.00, 8499.00, 20, 'https://aka.doubaocdn.com/s/c8VXm44z7L', '{"focal":"56mm","aperture":"F1.2","mount":"X","weight":"445g"}', 1, 112),
(3, 4, 'Peak Design Travel Tripod 碳纤维', 'Peak Design', 'TT-CB-5-150-AL-1', '创新旅行三脚架，折叠后仅39cm，碳纤维材质，球台一体化', 4999.00, 5999.00, 25, 'https://aka.doubaocdn.com/s/hgG3iynWSV', '{"material":"碳纤维","max_load":"9kg","height":"152cm","weight":"1.27kg"}', 1, 145),
(3, 4, 'Benro Mach3 TMA38CL 三脚架', 'Benro', 'TMA38CL', '铝合金专业三脚架，中轴横置，9层碳纤维，承重18kg', 1999.00, 2499.00, 30, 'https://aka.doubaocdn.com/s/a9FpdPpTxT', '{"material":"碳纤维","max_load":"18kg","height":"170cm","weight":"2.1kg"}', 1, 89),
(3, 4, 'Leofoto LS-365C 碳纤维三脚架', 'Leofoto', 'LS-365C', '5节碳纤维三脚架，紧凑轻便，配LH-47云台，旅行摄影', 2999.00, 3499.00, 22, 'https://aka.doubaocdn.com/s/U9MQVzD3Vh', '{"material":"碳纤维","max_load":"15kg","height":"155cm","weight":"1.6kg"}', 1, 67),
(3, 4, 'Vanguard Alta Pro 2+ 三脚架', 'Vanguard', 'Alta Pro 2+ 263AB', '中轴可多角度倾斜，铝合金材质，专业稳定，创意拍摄', 1599.00, 1999.00, 35, 'https://aka.doubaocdn.com/s/MuAGgiHx7l', '{"material":"铝合金","max_load":"7kg","height":"165cm","weight":"2.2kg"}', 1, 178),
(3, 4, 'Manfrotto Befree GT 三脚架', 'Manfrotto', 'Befree GT', '反折旅行三脚架，铝合金材质，496球台，便携专业', 1999.00, 2499.00, 28, 'https://aka.doubaocdn.com/s/1LIgwT0i05', '{"material":"铝合金","max_load":"10kg","height":"150cm","weight":"1.7kg"}', 1, 123),
(3, 6, 'Godox AD400Pro 外拍闪光灯', 'Godox', 'AD400Pro', '400Ws大功率外拍灯，TTL/HSS，保荣卡口，锂电供电', 3999.00, 4699.00, 20, 'https://aka.doubaocdn.com/s/Xdup667tF2', '{"power":"400Ws","battery":"锂电池","recycle":"0.01-1s","weight":"2.24kg"}', 1, 89),
(3, 6, 'Profoto A1X 机顶闪光灯', 'Profoto', 'A1X', '专业机顶闪光灯，圆头灯头，TTL自动，Air Remote遥控', 6999.00, 7999.00, 10, 'https://aka.doubaocdn.com/s/GHGmYV8okR', '{"guide_no":"98","battery":"锂电池","recycle":"1.3s","weight":"560g"}', 1, 34),
(3, 6, 'Godox V860III 机顶闪光灯', 'Godox', 'V860III', '三代机顶灯，TTL/HSS，锂电供电，圆头灯头，高性价比', 899.00, 1099.00, 50, 'https://aka.doubaocdn.com/s/QTvUuUiUpM', '{"guide_no":"60","battery":"锂电池","recycle":"1.5s","weight":"530g"}', 1, 234),
(3, 15, 'Godox SL-60W LED补光灯', 'Godox', 'SL-60W', '60W白光LED，5600K色温，保荣卡口，视频直播常亮灯', 699.00, 899.00, 45, 'https://aka.doubaocdn.com/s/jyBsddSXVJ', '{"power":"60W","color_temp":"5600K","cri":"95+","mount":"保荣口"}', 1, 345),
(3, 15, 'Aputure 120D II LED补光灯', 'Aputure', '120D II', '180W白光LED，CRI 96+，Sidus Link控制，专业影视灯', 2999.00, 3499.00, 20, 'https://aka.doubaocdn.com/s/RMbKYV0YYV', '{"power":"180W","color_temp":"5600K","cri":"96+","mount":"保荣口"}', 1, 156),
(3, 15, 'Aputure 300X 双色温LED灯', 'Aputure', '300X', '350W双色温LED，2700K-6500K可调，专业影视制作', 4999.00, 5999.00, 12, 'https://aka.doubaocdn.com/s/azbpXV8dUu', '{"power":"350W","color_temp":"2700-6500K","cri":"96+","mount":"保荣口"}', 1, 67),
(3, 15, 'Neewer 660 RGB LED补光灯', 'Neewer', '660 RGB', '660颗灯珠RGB全彩，双色温，APP控制，平板补光灯', 399.00, 549.00, 60, 'https://aka.doubaocdn.com/s/eLUwUeqO4C', '{"power":"40W","color_temp":"3200-5600K","cri":"95+","battery":"NP-F"}', 1, 278),
(3, 15, 'Godox ML60 便携LED灯', 'Godox', 'ML60', '60W便携LED，静音模式，保荣卡口，轻便外拍', 1299.00, 1599.00, 30, 'https://aka.doubaocdn.com/s/fFOLjnVdZx', '{"power":"60W","color_temp":"5600K","cri":"96+","weight":"0.77kg"}', 1, 134),
(3, 13, 'SanDisk Extreme Pro 256GB SD UHS-II', 'SanDisk', 'SDSDXDK-256G', 'UHS-II V90高速SD卡，读取300MB/s，8K视频专业存储', 899.00, 1099.00, 80, 'https://aka.doubaocdn.com/s/XM3wuePNjV', '{"capacity":"256GB","speed":"300MB/s","type":"SDXC UHS-II","class":"V90"}', 1, 267),
(3, 13, 'SanDisk Extreme Pro CFexpress 128GB', 'SanDisk', 'SDCFE-128G', 'CFexpress Type B，读取1700MB/s，专业相机高速连拍', 1299.00, 1599.00, 50, 'https://aka.doubaocdn.com/s/XVIbl2E3CH', '{"capacity":"128GB","speed":"1700MB/s","type":"CFexpress B","class":"VPG400"}', 1, 145),
(3, 13, 'Sony CFexpress Type A 160GB', 'Sony', 'CEA-G160T', 'CFexpress Type A，读取800MB/s，小巧高速，Sony专用', 1999.00, 2499.00, 30, 'https://aka.doubaocdn.com/s/XhGhiAUBam', '{"capacity":"160GB","speed":"800MB/s","type":"CFexpress A","class":"VPG400"}', 1, 89),
(3, 13, 'Lexar 128GB SD UHS-II 2000x', 'Lexar', 'LSD2000128G', 'UHS-II V90高速SD，读取300MB/s，8K视频录制', 499.00, 699.00, 70, 'https://aka.doubaocdn.com/s/VqbcvTFfVF', '{"capacity":"128GB","speed":"300MB/s","type":"SDXC UHS-II","class":"V90"}', 1, 198),
(3, 13, 'Samsung EVO Select 256GB microSD', 'Samsung', 'MB-ME256GA', 'U3 V30 A2 microSD，读取130MB/s，运动相机无人机首选', 199.00, 299.00, 150, 'https://aka.doubaocdn.com/s/Kq5VUTUIhp', '{"capacity":"256GB","speed":"130MB/s","type":"microSDXC","class":"U3 V30"}', 1, 456),
(3, 13, 'ProGrade Digital 128GB CFexpress', 'ProGrade', 'PGCFX128G', 'CFexpress Type B金系列，读取1700MB/s，专业工作流', 999.00, 1299.00, 40, 'https://aka.doubaocdn.com/s/KxHv2BtRhp', '{"capacity":"128GB","speed":"1700MB/s","type":"CFexpress B","class":"VPG130"}', 1, 78),
(3, 10, 'WANDRD PRVKE 31L 摄影背包', 'WANDRD', 'PRVKE-31', '31L多功能摄影背包，卷盖设计，侧开快取，防泼水', 1999.00, 2499.00, 25, 'https://aka.doubaocdn.com/s/vI6yUGy46C', '{"capacity":"31L","laptop":"16寸","material":"防水尼龙","weight":"1.6kg"}', 1, 167),
(3, 10, 'Billingham Hadley Pro 摄影包', 'Billingham', 'Hadley Pro', '英国手工制作，帆布配皮革，经典单肩摄影包，复古优雅', 2999.00, 3499.00, 15, 'https://aka.doubaocdn.com/s/yJi0rUTdfe', '{"capacity":"12L","laptop":"13寸","material":"帆布/皮革","weight":"1.2kg"}', 1, 45),
(3, 10, 'Peak Design Everyday Sling 10L', 'Peak Design', 'BEDS-10', '10L单肩斜挎包，FlexFold分隔，侧开快取，日常通勤', 999.00, 1299.00, 40, 'https://aka.doubaocdn.com/s/zhC52pw0na', '{"capacity":"10L","laptop":"13寸","material":"400D尼龙","weight":"0.9kg"}', 1, 234),
(3, 10, 'Lowepro Flipside 400 AW II', 'Lowepro', 'LP37129', '背部开启防盗设计，全天候防雨罩，可装机身+7镜头', 899.00, 1199.00, 35, 'https://aka.doubaocdn.com/s/fiU1QNJXum', '{"capacity":"25L","laptop":"10寸","material":"尼龙","weight":"1.6kg"}', 1, 189),
(3, 10, 'Shimoda Explore V2 30 背包', 'Shimoda', '520-154', '30L旅行摄影包，模块化内胆，登机尺寸，户外探险', 2299.00, 2799.00, 18, 'https://aka.doubaocdn.com/s/Y1CUQaaUuw', '{"capacity":"30L","laptop":"16寸","material":"420D尼龙","weight":"1.9kg"}', 1, 78),
(3, 11, 'NiSi V7 100mm 滤镜支架套装', 'NiSi', 'V7 Kit', '100mm方形滤镜支架，含真彩CPL，风光摄影专业套装', 1299.00, 1599.00, 30, 'https://aka.doubaocdn.com/s/UBDtNj65eR', '{"size":"100mm","type":"支架套装","includes":"CPL+支架+包","material":"铝合金"}', 1, 134),
(3, 11, 'Tiffen 77mm 可变ND滤镜', 'Tiffen', '77VND', '77mm可变中灰密度镜，2-8档可调，美国制造，视频必备', 599.00, 799.00, 40, 'https://aka.doubaocdn.com/s/f8UWclDGF2', '{"size":"77mm","type":"可变ND","range":"2-8档","material":"光学玻璃"}', 1, 178),
(3, 11, 'Hoya Evo 77mm CPL偏振镜', 'Hoya', 'Evo CPL 77mm', '77mm环形偏振镜，多层镀膜，消除反光，增加饱和度', 399.00, 549.00, 55, 'https://aka.doubaocdn.com/s/5sa0b9rrw4', '{"size":"77mm","type":"CPL","coating":"多层镀膜","frame":"超薄"}', 1, 267),
(3, 11, 'Breakthrough X4 ND 6档滤镜', 'Breakthrough', 'X4 ND 6-Stop', 'X4系列固定ND镜，6档减光，黄铜镜框，纳米镀膜', 699.00, 899.00, 30, 'https://aka.doubaocdn.com/s/VnV2JMD8Vz', '{"size":"77mm","type":"固定ND","stops":"6档","frame":"黄铜"}', 1, 98),
(3, 9, 'DJI RS4 Pro 相机稳定器', 'DJI', 'RS4 Pro', '专业三轴稳定器，载重4.5kg，LiDAR对焦，无线图传', 5499.00, 6499.00, 15, 'https://aka.doubaocdn.com/s/kiQHjGxuUI', '{"payload":"4.5kg","battery":"12小时","weight":"1.6kg","axis":"三轴"}', 1, 89),
(3, 9, 'DJI RS3 Mini 稳定器', 'DJI', 'RS3 Mini', '轻便三轴稳定器，载重2kg，仅795g，微单手机通用', 1299.00, 1599.00, 40, 'https://aka.doubaocdn.com/s/924SzUHWLY', '{"payload":"2kg","battery":"10小时","weight":"795g","axis":"三轴"}', 1, 234),
(3, 9, 'DJI Osmo Pocket 3 口袋云台', 'DJI', 'Osmo Pocket 3', '1英寸CMOS口袋云台相机，4K120p，三轴机械增稳，Vlog神器', 3499.00, 4199.00, 35, 'https://aka.doubaocdn.com/s/IAaG7J62lX', '{"sensor":"1英寸CMOS","video":"4K 120p","weight":"179g","screen":"2英寸旋转屏"}', 1, 312),
(3, 9, 'Zhiyun Crane 4 稳定器', 'Zhiyun', 'Crane 4', '专业三轴稳定器，载重6kg，内置补光灯，腕托设计', 2999.00, 3499.00, 20, 'https://aka.doubaocdn.com/s/AHW0fSzjhK', '{"payload":"6kg","battery":"12小时","weight":"1.7kg","axis":"三轴"}', 1, 123),
(3, 9, 'Moza AirCross 3 稳定器', 'Moza', 'AirCross 3', '可变换形态三轴稳定器，载重3.2kg，多种握持方式', 1999.00, 2499.00, 25, 'https://aka.doubaocdn.com/s/tML5i5EmYz', '{"payload":"3.2kg","battery":"20小时","weight":"1.3kg","axis":"三轴"}', 1, 67),
(3, 7, 'DJI Mavic 3 Pro 航拍无人机', 'DJI', 'Mavic 3 Pro', '三摄旗舰航拍，4/3 CMOS哈苏相机，43分钟续航，全向避障', 10999.00, 12999.00, 18, 'https://aka.doubaocdn.com/s/spk3AiVLZ1', '{"weight":"958g","camera":"4/3哈苏+双长焦","battery":"43分钟","video":"5.1K"}', 1, 156),
(3, 7, 'DJI Air 3 航拍无人机', 'DJI', 'Air 3', '双主摄航拍，1/1.3英寸CMOS，46分钟续航，全向避障', 6999.00, 8299.00, 25, 'https://aka.doubaocdn.com/s/0uNFQJ9Xun', '{"weight":"720g","camera":"双1/1.3英寸","battery":"46分钟","video":"4K HDR"}', 1, 198),
(3, 7, 'DJI Avata 2 穿越无人机', 'DJI', 'Avata 2', 'FPV沉浸式飞行，4K60p，一键花飞，桨叶保护罩', 4999.00, 5999.00, 22, 'https://aka.doubaocdn.com/s/gDgg6vkHUf', '{"weight":"377g","camera":"1/1.3英寸","battery":"23分钟","video":"4K 60p"}', 1, 145),
(3, 7, 'DJI Mini 3 Pro 航拍无人机', 'DJI', 'Mini 3 Pro', '249g轻量化，4K/60p HDR，三向避障，竖拍模式', 3999.00, 4799.00, 30, 'https://aka.doubaocdn.com/s/iGLu4evTjE', '{"weight":"249g","camera":"1/1.3英寸","battery":"34分钟","video":"4K 60p"}', 1, 267),
(3, 7, 'Autel EVO Lite+ 无人机', 'Autel', 'EVO Lite+', '1英寸CMOS，6K视频，40分钟续航，三向避障', 5999.00, 6999.00, 15, 'https://aka.doubaocdn.com/s/nhkPRTU4U8', '{"weight":"835g","camera":"1英寸CMOS","battery":"40分钟","video":"6K"}', 1, 56),
(3, 8, 'GoPro HERO13 Black 运动相机', 'GoPro', 'HERO13 Black', '5.3K60视频，HyperSmooth 6.0防抖，HB系列镜头，防水10米', 2799.00, 3299.00, 40, 'https://aka.doubaocdn.com/s/zxIVENcXjq', '{"video":"5.3K60","photo":"27MP","waterproof":"10m","weight":"154g"}', 1, 178),
(3, 8, 'Insta360 X4 全景运动相机', 'Insta360', 'X4', '8K全景视频，FlowState防抖，隐形自拍杆，360度拍摄', 3299.00, 3999.00, 35, 'https://aka.doubaocdn.com/s/bTCvXPnohU', '{"video":"8K全景","photo":"72MP","waterproof":"10m","weight":"203g"}', 1, 234),
(3, 8, 'DJI Osmo Action 5 Pro 运动相机', 'DJI', 'Action 5 Pro', '1/1.3英寸传感器，4K120p，防水20米，超长续航', 2499.00, 2999.00, 38, 'https://aka.doubaocdn.com/s/jlWtjVv2z7', '{"video":"4K 120p","photo":"40MP","waterproof":"20m","weight":"145g"}', 1, 198),
(3, 8, 'Insta360 Ace Pro 运动相机', 'Insta360', 'Ace Pro', '徕卡联名镜头，1/1.3英寸，AI降噪，翻转触摸屏', 2599.00, 3199.00, 30, 'https://aka.doubaocdn.com/s/QVnb2rIg8m', '{"video":"4K 30p","photo":"48MP","waterproof":"12m","weight":"179g"}', 1, 167),
(3, 14, 'Rode VideoMic NTG 机顶麦克风', 'Rode', 'VideoMic NTG', '广播级机顶麦，USB-C直连，可充电，增益控制，Vlog录音', 1599.00, 1899.00, 35, 'https://aka.doubaocdn.com/s/ccfYvIUMpo', '{"type":"枪式","connector":"3.5mm/USB-C","battery":"30小时","weight":"176g"}', 1, 234),
(3, 14, 'Rode Wireless GO II 无线麦克风', 'Rode', 'Wireless GO II', '双通道无线领夹麦，200米传输，板载录音，直播采访', 1999.00, 2499.00, 40, 'https://aka.doubaocdn.com/s/kzvYkNbcQI', '{"type":"无线领夹","range":"200m","battery":"7小时","weight":"32g"}', 1, 312),
(3, 14, 'DJI Mic 2 无线麦克风', 'DJI', 'Mic 2', '专业无线领夹麦，智能降噪，250米传输，蓝牙直连', 2499.00, 2999.00, 30, 'https://aka.doubaocdn.com/s/FMtrswOHnH', '{"type":"无线领夹","range":"250m","battery":"6小时","weight":"32g"}', 1, 198),
(3, 14, 'Hollyland Lark M1 无线麦克风', 'Hollyland', 'Lark M1', '入门无线领夹麦，200米传输，即插即用，高性价比', 699.00, 899.00, 50, 'https://aka.doubaocdn.com/s/C5ZdUU17TJ', '{"type":"无线领夹","range":"200m","battery":"8小时","weight":"26g"}', 1, 345),
(3, 12, 'Sony NP-FZ100 原装电池', 'Sony', 'NP-FZ100', '2280mAh大容量电池，兼容A7M4/A7R5/A9III等', 499.00, 599.00, 100, 'https://aka.doubaocdn.com/s/u8oBD83VmJ', '{"capacity":"2280mAh","voltage":"7.2V","type":"锂电池","compatible":"A7M4/A7R5/A9III"}', 1, 456),
(3, 12, 'Canon BG-R10 电池手柄', 'Canon', 'BG-R10', 'R5/R6专用电池手柄，竖拍控制，双电池续航加倍', 1599.00, 1999.00, 25, 'https://aka.doubaocdn.com/s/UpLQEBXNFf', '{"compatible":"R5/R6/R5C/R6II","battery":"2xLP-E6NH","type":"电池手柄","weight":"370g"}', 1, 89),
(3, 12, 'Nikon EN-EL15c 原装电池', 'Nikon', 'EN-EL15c', '2280mAh锂电池，兼容Z5/Z6/Z7/Z8等Z系列', 399.00, 499.00, 80, 'https://aka.doubaocdn.com/s/IRH7Zo4ShU', '{"capacity":"2280mAh","voltage":"7.0V","type":"锂电池","compatible":"Z5/Z6II/Z7II/Z8"}', 1, 234),
(3, 18, 'Atomos Ninja V 监视器记录仪', 'Atomos', 'Ninja V', '5英寸HDR监视器记录仪，ProRes RAW录制，1000尼特亮度', 3999.00, 4699.00, 15, 'https://aka.doubaocdn.com/s/hp444hWIJ6', '{"screen":"5英寸","brightness":"1000nit","resolution":"1920x1080","recording":"ProRes RAW"}', 1, 78),
(3, 16, 'BlackRapid 相机背带', 'BlackRapid', 'Sport Breathe', '斜挎式相机背带，减震设计，快速拍摄，户外摄影', 399.00, 499.00, 45, 'https://aka.doubaocdn.com/s/l0Wcx4vPRN', '{"type":"斜挎背带","material":"尼龙","width":"5cm","weight":"150g"}', 1, 167),
(3, 16, 'Peak Design Capture Clip 快挂', 'Peak Design', 'CC-S-3', '背包带快挂系统，Arca快装板，秒取秒放，户外徒步', 499.00, 599.00, 55, 'https://aka.doubaocdn.com/s/z8ZifjlmaR', '{"type":"快挂夹","mount":"Arca","material":"铝合金","weight":"84g"}', 1, 278),
(3, 17, 'LensPen 镜头清洁笔套装', 'LensPen', 'Original', '碳粉清洁笔+气吹+清洁布，镜头滤镜快速清洁，便携', 99.00, 149.00, 120, 'https://aka.doubaocdn.com/s/6pSlOBowbh', '{"type":"清洁套装","includes":"清洁笔+气吹+布","battery":"无需","weight":"50g"}', 1, 567),
(3, 19, 'SmallRig 相机兔笼', 'SmallRig', 'Black Mamba Cage', '适用于Canon R5/R6，铝合金兔笼，多阿莱定位孔，扩展配件', 599.00, 799.00, 35, 'https://aka.doubaocdn.com/s/X1sBeNPCU3', '{"compatible":"R5/R6","material":"铝合金","mount":"阿莱/1/4螺孔","weight":"230g"}', 1, 134),
(3, 15, 'Aputure Light Dome III 柔光箱', 'Aputure', 'Light Dome III', '90cm抛物线柔光箱，快装设计，保荣卡口，含网格', 899.00, 1099.00, 30, 'https://aka.doubaocdn.com/s/tLpCVIgIXv', '{"size":"90cm","type":"抛物线柔光箱","mount":"保荣口","includes":"柔光布+网格"}', 1, 178);

-- 轮播图
INSERT INTO carousel (title, image_url, link_url, sort_order, status) VALUES
('Sony A9 III 全局快门旗舰', 'https://aka.doubaocdn.com/s/gGoPVRGkkO', '/product/45', 1, 1),
('Canon EOS R5 专业之选', 'https://aka.doubaocdn.com/s/ldCyeBUwH6', '/product/12', 2, 1),
('DJI Mavic 3 Pro 航拍旗舰', 'https://aka.doubaocdn.com/s/spk3AiVLZ1', '/product/116', 3, 1),
('Leica Q3 德系精工', 'https://aka.doubaocdn.com/s/yZIxKUjWow', '/product/57', 4, 1),
('Sony FE 70-200mm GM II', 'https://aka.doubaocdn.com/s/lKUVr2sw0T', '/product/68', 5, 1);

-- 公告
INSERT INTO announcement (title, content, is_top) VALUES
('欢迎来到镜界摄影器材销售网站', '镜界摄影器材销售网站正式上线！本站提供专业相机、镜头及摄影配件的在线销售服务，正品保障，全国联保。', 1),
('春节期间发货安排', '春节期间（2月10日-2月17日）订单将于2月18日起陆续发货，敬请谅解。', 0),
('新用户注册即享优惠券', '新注册用户可领取满2000减100优惠券一张，有效期30天。', 0);

SET FOREIGN_KEY_CHECKS = 1;

