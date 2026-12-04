-- ============================================================
-- 增量更新：新增7个分类 + 100个商品 + 更新轮播图
-- ============================================================
USE jingjie_camera;
SET FOREIGN_KEY_CHECKS = 0;

-- 新增分类
INSERT INTO category (name, sort_order) VALUES
('存储卡', 13),
('麦克风音频', 14),
('LED补光灯', 15),
('背带快挂', 16),
('清洁养护', 17),
('监视器', 18),
('兔笼配件', 19);

-- 新增100个商品
INSERT INTO product (merchant_id, category_id, name, brand, model, description, price, original_price, stock, main_image, specs, status, sales) VALUES
-- ===== 微单相机 20个 =====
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

-- ===== 镜头 25个 =====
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

-- ===== 三脚架 5个 =====
(3, 4, 'Peak Design Travel Tripod 碳纤维', 'Peak Design', 'TT-CB-5-150-AL-1', '创新旅行三脚架，折叠后仅39cm，碳纤维材质，球台一体化', 4999.00, 5999.00, 25, 'https://aka.doubaocdn.com/s/hgG3iynWSV', '{"material":"碳纤维","max_load":"9kg","height":"152cm","weight":"1.27kg"}', 1, 145),
(3, 4, 'Benro Mach3 TMA38CL 三脚架', 'Benro', 'TMA38CL', '铝合金专业三脚架，中轴横置，9层碳纤维，承重18kg', 1999.00, 2499.00, 30, 'https://aka.doubaocdn.com/s/a9FpdPpTxT', '{"material":"碳纤维","max_load":"18kg","height":"170cm","weight":"2.1kg"}', 1, 89),
(3, 4, 'Leofoto LS-365C 碳纤维三脚架', 'Leofoto', 'LS-365C', '5节碳纤维三脚架，紧凑轻便，配LH-47云台，旅行摄影', 2999.00, 3499.00, 22, 'https://aka.doubaocdn.com/s/U9MQVzD3Vh', '{"material":"碳纤维","max_load":"15kg","height":"155cm","weight":"1.6kg"}', 1, 67),
(3, 4, 'Vanguard Alta Pro 2+ 三脚架', 'Vanguard', 'Alta Pro 2+ 263AB', '中轴可多角度倾斜，铝合金材质，专业稳定，创意拍摄', 1599.00, 1999.00, 35, 'https://aka.doubaocdn.com/s/MuAGgiHx7l', '{"material":"铝合金","max_load":"7kg","height":"165cm","weight":"2.2kg"}', 1, 178),
(3, 4, 'Manfrotto Befree GT 三脚架', 'Manfrotto', 'Befree GT', '反折旅行三脚架，铝合金材质，496球台，便携专业', 1999.00, 2499.00, 28, 'https://aka.doubaocdn.com/s/1LIgwT0i05', '{"material":"铝合金","max_load":"10kg","height":"150cm","weight":"1.7kg"}', 1, 123),

-- ===== 闪光灯 3个 =====
(3, 6, 'Godox AD400Pro 外拍闪光灯', 'Godox', 'AD400Pro', '400Ws大功率外拍灯，TTL/HSS，保荣卡口，锂电供电', 3999.00, 4699.00, 20, 'https://aka.doubaocdn.com/s/Xdup667tF2', '{"power":"400Ws","battery":"锂电池","recycle":"0.01-1s","weight":"2.24kg"}', 1, 89),
(3, 6, 'Profoto A1X 机顶闪光灯', 'Profoto', 'A1X', '专业机顶闪光灯，圆头灯头，TTL自动，Air Remote遥控', 6999.00, 7999.00, 10, 'https://aka.doubaocdn.com/s/GHGmYV8okR', '{"guide_no":"98","battery":"锂电池","recycle":"1.3s","weight":"560g"}', 1, 34),
(3, 6, 'Godox V860III 机顶闪光灯', 'Godox', 'V860III', '三代机顶灯，TTL/HSS，锂电供电，圆头灯头，高性价比', 899.00, 1099.00, 50, 'https://aka.doubaocdn.com/s/QTvUuUiUpM', '{"guide_no":"60","battery":"锂电池","recycle":"1.5s","weight":"530g"}', 1, 234),

-- ===== LED补光灯 5个 =====
(3, 15, 'Godox SL-60W LED补光灯', 'Godox', 'SL-60W', '60W白光LED，5600K色温，保荣卡口，视频直播常亮灯', 699.00, 899.00, 45, 'https://aka.doubaocdn.com/s/jyBsddSXVJ', '{"power":"60W","color_temp":"5600K","cri":"95+","mount":"保荣口"}', 1, 345),
(3, 15, 'Aputure 120D II LED补光灯', 'Aputure', '120D II', '180W白光LED，CRI 96+，Sidus Link控制，专业影视灯', 2999.00, 3499.00, 20, 'https://aka.doubaocdn.com/s/RMbKYV0YYV', '{"power":"180W","color_temp":"5600K","cri":"96+","mount":"保荣口"}', 1, 156),
(3, 15, 'Aputure 300X 双色温LED灯', 'Aputure', '300X', '350W双色温LED，2700K-6500K可调，专业影视制作', 4999.00, 5999.00, 12, 'https://aka.doubaocdn.com/s/azbpXV8dUu', '{"power":"350W","color_temp":"2700-6500K","cri":"96+","mount":"保荣口"}', 1, 67),
(3, 15, 'Neewer 660 RGB LED补光灯', 'Neewer', '660 RGB', '660颗灯珠RGB全彩，双色温，APP控制，平板补光灯', 399.00, 549.00, 60, 'https://aka.doubaocdn.com/s/eLUwUeqO4C', '{"power":"40W","color_temp":"3200-5600K","cri":"95+","battery":"NP-F"}', 1, 278),
(3, 15, 'Godox ML60 便携LED灯', 'Godox', 'ML60', '60W便携LED，静音模式，保荣卡口，轻便外拍', 1299.00, 1599.00, 30, 'https://aka.doubaocdn.com/s/fFOLjnVdZx', '{"power":"60W","color_temp":"5600K","cri":"96+","weight":"0.77kg"}', 1, 134),

-- ===== 存储卡 6个 =====
(3, 13, 'SanDisk Extreme Pro 256GB SD UHS-II', 'SanDisk', 'SDSDXDK-256G', 'UHS-II V90高速SD卡，读取300MB/s，8K视频专业存储', 899.00, 1099.00, 80, 'https://aka.doubaocdn.com/s/XM3wuePNjV', '{"capacity":"256GB","speed":"300MB/s","type":"SDXC UHS-II","class":"V90"}', 1, 267),
(3, 13, 'SanDisk Extreme Pro CFexpress 128GB', 'SanDisk', 'SDCFE-128G', 'CFexpress Type B，读取1700MB/s，专业相机高速连拍', 1299.00, 1599.00, 50, 'https://aka.doubaocdn.com/s/XVIbl2E3CH', '{"capacity":"128GB","speed":"1700MB/s","type":"CFexpress B","class":"VPG400"}', 1, 145),
(3, 13, 'Sony CFexpress Type A 160GB', 'Sony', 'CEA-G160T', 'CFexpress Type A，读取800MB/s，小巧高速，Sony专用', 1999.00, 2499.00, 30, 'https://aka.doubaocdn.com/s/XhGhiAUBam', '{"capacity":"160GB","speed":"800MB/s","type":"CFexpress A","class":"VPG400"}', 1, 89),
(3, 13, 'Lexar 128GB SD UHS-II 2000x', 'Lexar', 'LSD2000128G', 'UHS-II V90高速SD，读取300MB/s，8K视频录制', 499.00, 699.00, 70, 'https://aka.doubaocdn.com/s/VqbcvTFfVF', '{"capacity":"128GB","speed":"300MB/s","type":"SDXC UHS-II","class":"V90"}', 1, 198),
(3, 13, 'Samsung EVO Select 256GB microSD', 'Samsung', 'MB-ME256GA', 'U3 V30 A2 microSD，读取130MB/s，运动相机无人机首选', 199.00, 299.00, 150, 'https://aka.doubaocdn.com/s/Kq5VUTUIhp', '{"capacity":"256GB","speed":"130MB/s","type":"microSDXC","class":"U3 V30"}', 1, 456),
(3, 13, 'ProGrade Digital 128GB CFexpress', 'ProGrade', 'PGCFX128G', 'CFexpress Type B金系列，读取1700MB/s，专业工作流', 999.00, 1299.00, 40, 'https://aka.doubaocdn.com/s/KxHv2BtRhp', '{"capacity":"128GB","speed":"1700MB/s","type":"CFexpress B","class":"VPG130"}', 1, 78),

-- ===== 相机包 5个 =====
(3, 10, 'WANDRD PRVKE 31L 摄影背包', 'WANDRD', 'PRVKE-31', '31L多功能摄影背包，卷盖设计，侧开快取，防泼水', 1999.00, 2499.00, 25, 'https://aka.doubaocdn.com/s/vI6yUGy46C', '{"capacity":"31L","laptop":"16寸","material":"防水尼龙","weight":"1.6kg"}', 1, 167),
(3, 10, 'Billingham Hadley Pro 摄影包', 'Billingham', 'Hadley Pro', '英国手工制作，帆布配皮革，经典单肩摄影包，复古优雅', 2999.00, 3499.00, 15, 'https://aka.doubaocdn.com/s/yJi0rUTdfe', '{"capacity":"12L","laptop":"13寸","material":"帆布/皮革","weight":"1.2kg"}', 1, 45),
(3, 10, 'Peak Design Everyday Sling 10L', 'Peak Design', 'BEDS-10', '10L单肩斜挎包，FlexFold分隔，侧开快取，日常通勤', 999.00, 1299.00, 40, 'https://aka.doubaocdn.com/s/zhC52pw0na', '{"capacity":"10L","laptop":"13寸","material":"400D尼龙","weight":"0.9kg"}', 1, 234),
(3, 10, 'Lowepro Flipside 400 AW II', 'Lowepro', 'LP37129', '背部开启防盗设计，全天候防雨罩，可装机身+7镜头', 899.00, 1199.00, 35, 'https://aka.doubaocdn.com/s/fiU1QNJXum', '{"capacity":"25L","laptop":"10寸","material":"尼龙","weight":"1.6kg"}', 1, 189),
(3, 10, 'Shimoda Explore V2 30 背包', 'Shimoda', '520-154', '30L旅行摄影包，模块化内胆，登机尺寸，户外探险', 2299.00, 2799.00, 18, 'https://aka.doubaocdn.com/s/Y1CUQaaUuw', '{"capacity":"30L","laptop":"16寸","material":"420D尼龙","weight":"1.9kg"}', 1, 78),

-- ===== 滤镜 4个 =====
(3, 11, 'NiSi V7 100mm 滤镜支架套装', 'NiSi', 'V7 Kit', '100mm方形滤镜支架，含真彩CPL，风光摄影专业套装', 1299.00, 1599.00, 30, 'https://aka.doubaocdn.com/s/UBDtNj65eR', '{"size":"100mm","type":"支架套装","includes":"CPL+支架+包","material":"铝合金"}', 1, 134),
(3, 11, 'Tiffen 77mm 可变ND滤镜', 'Tiffen', '77VND', '77mm可变中灰密度镜，2-8档可调，美国制造，视频必备', 599.00, 799.00, 40, 'https://aka.doubaocdn.com/s/f8UWclDGF2', '{"size":"77mm","type":"可变ND","range":"2-8档","material":"光学玻璃"}', 1, 178),
(3, 11, 'Hoya Evo 77mm CPL偏振镜', 'Hoya', 'Evo CPL 77mm', '77mm环形偏振镜，多层镀膜，消除反光，增加饱和度', 399.00, 549.00, 55, 'https://aka.doubaocdn.com/s/5sa0b9rrw4', '{"size":"77mm","type":"CPL","coating":"多层镀膜","frame":"超薄"}', 1, 267),
(3, 11, 'Breakthrough X4 ND 6档滤镜', 'Breakthrough', 'X4 ND 6-Stop', 'X4系列固定ND镜，6档减光，黄铜镜框，纳米镀膜', 699.00, 899.00, 30, 'https://aka.doubaocdn.com/s/VnV2JMD8Vz', '{"size":"77mm","type":"固定ND","stops":"6档","frame":"黄铜"}', 1, 98),

-- ===== 云台稳定器 5个 =====
(3, 9, 'DJI RS4 Pro 相机稳定器', 'DJI', 'RS4 Pro', '专业三轴稳定器，载重4.5kg，LiDAR对焦，无线图传', 5499.00, 6499.00, 15, 'https://aka.doubaocdn.com/s/kiQHjGxuUI', '{"payload":"4.5kg","battery":"12小时","weight":"1.6kg","axis":"三轴"}', 1, 89),
(3, 9, 'DJI RS3 Mini 稳定器', 'DJI', 'RS3 Mini', '轻便三轴稳定器，载重2kg，仅795g，微单手机通用', 1299.00, 1599.00, 40, 'https://aka.doubaocdn.com/s/924SzUHWLY', '{"payload":"2kg","battery":"10小时","weight":"795g","axis":"三轴"}', 1, 234),
(3, 9, 'DJI Osmo Pocket 3 口袋云台', 'DJI', 'Osmo Pocket 3', '1英寸CMOS口袋云台相机，4K120p，三轴机械增稳，Vlog神器', 3499.00, 4199.00, 35, 'https://aka.doubaocdn.com/s/IAaG7J62lX', '{"sensor":"1英寸CMOS","video":"4K 120p","weight":"179g","screen":"2英寸旋转屏"}', 1, 312),
(3, 9, 'Zhiyun Crane 4 稳定器', 'Zhiyun', 'Crane 4', '专业三轴稳定器，载重6kg，内置补光灯，腕托设计', 2999.00, 3499.00, 20, 'https://aka.doubaocdn.com/s/AHW0fSzjhK', '{"payload":"6kg","battery":"12小时","weight":"1.7kg","axis":"三轴"}', 1, 123),
(3, 9, 'Moza AirCross 3 稳定器', 'Moza', 'AirCross 3', '可变换形态三轴稳定器，载重3.2kg，多种握持方式', 1999.00, 2499.00, 25, 'https://aka.doubaocdn.com/s/tML5i5EmYz', '{"payload":"3.2kg","battery":"20小时","weight":"1.3kg","axis":"三轴"}', 1, 67),

-- ===== 无人机 5个 =====
(3, 7, 'DJI Mavic 3 Pro 航拍无人机', 'DJI', 'Mavic 3 Pro', '三摄旗舰航拍，4/3 CMOS哈苏相机，43分钟续航，全向避障', 10999.00, 12999.00, 18, 'https://aka.doubaocdn.com/s/spk3AiVLZ1', '{"weight":"958g","camera":"4/3哈苏+双长焦","battery":"43分钟","video":"5.1K"}', 1, 156),
(3, 7, 'DJI Air 3 航拍无人机', 'DJI', 'Air 3', '双主摄航拍，1/1.3英寸CMOS，46分钟续航，全向避障', 6999.00, 8299.00, 25, 'https://aka.doubaocdn.com/s/0uNFQJ9Xun', '{"weight":"720g","camera":"双1/1.3英寸","battery":"46分钟","video":"4K HDR"}', 1, 198),
(3, 7, 'DJI Avata 2 穿越无人机', 'DJI', 'Avata 2', 'FPV沉浸式飞行，4K60p，一键花飞，桨叶保护罩', 4999.00, 5999.00, 22, 'https://aka.doubaocdn.com/s/gDgg6vkHUf', '{"weight":"377g","camera":"1/1.3英寸","battery":"23分钟","video":"4K 60p"}', 1, 145),
(3, 7, 'DJI Mini 3 Pro 航拍无人机', 'DJI', 'Mini 3 Pro', '249g轻量化，4K/60p HDR，三向避障，竖拍模式', 3999.00, 4799.00, 30, 'https://aka.doubaocdn.com/s/iGLu4evTjE', '{"weight":"249g","camera":"1/1.3英寸","battery":"34分钟","video":"4K 60p"}', 1, 267),
(3, 7, 'Autel EVO Lite+ 无人机', 'Autel', 'EVO Lite+', '1英寸CMOS，6K视频，40分钟续航，三向避障', 5999.00, 6999.00, 15, 'https://aka.doubaocdn.com/s/nhkPRTU4U8', '{"weight":"835g","camera":"1英寸CMOS","battery":"40分钟","video":"6K"}', 1, 56),

-- ===== 运动相机 4个 =====
(3, 8, 'GoPro HERO13 Black 运动相机', 'GoPro', 'HERO13 Black', '5.3K60视频，HyperSmooth 6.0防抖，HB系列镜头，防水10米', 2799.00, 3299.00, 40, 'https://aka.doubaocdn.com/s/zxIVENcXjq', '{"video":"5.3K60","photo":"27MP","waterproof":"10m","weight":"154g"}', 1, 178),
(3, 8, 'Insta360 X4 全景运动相机', 'Insta360', 'X4', '8K全景视频，FlowState防抖，隐形自拍杆，360度拍摄', 3299.00, 3999.00, 35, 'https://aka.doubaocdn.com/s/bTCvXPnohU', '{"video":"8K全景","photo":"72MP","waterproof":"10m","weight":"203g"}', 1, 234),
(3, 8, 'DJI Osmo Action 5 Pro 运动相机', 'DJI', 'Action 5 Pro', '1/1.3英寸传感器，4K120p，防水20米，超长续航', 2499.00, 2999.00, 38, 'https://aka.doubaocdn.com/s/jlWtjVv2z7', '{"video":"4K 120p","photo":"40MP","waterproof":"20m","weight":"145g"}', 1, 198),
(3, 8, 'Insta360 Ace Pro 运动相机', 'Insta360', 'Ace Pro', '徕卡联名镜头，1/1.3英寸，AI降噪，翻转触摸屏', 2599.00, 3199.00, 30, 'https://aka.doubaocdn.com/s/QVnb2rIg8m', '{"video":"4K 30p","photo":"48MP","waterproof":"12m","weight":"179g"}', 1, 167),

-- ===== 麦克风音频 4个 =====
(3, 14, 'Rode VideoMic NTG 机顶麦克风', 'Rode', 'VideoMic NTG', '广播级机顶麦，USB-C直连，可充电，增益控制，Vlog录音', 1599.00, 1899.00, 35, 'https://aka.doubaocdn.com/s/ccfYvIUMpo', '{"type":"枪式","connector":"3.5mm/USB-C","battery":"30小时","weight":"176g"}', 1, 234),
(3, 14, 'Rode Wireless GO II 无线麦克风', 'Rode', 'Wireless GO II', '双通道无线领夹麦，200米传输，板载录音，直播采访', 1999.00, 2499.00, 40, 'https://aka.doubaocdn.com/s/kzvYkNbcQI', '{"type":"无线领夹","range":"200m","battery":"7小时","weight":"32g"}', 1, 312),
(3, 14, 'DJI Mic 2 无线麦克风', 'DJI', 'Mic 2', '专业无线领夹麦，智能降噪，250米传输，蓝牙直连', 2499.00, 2999.00, 30, 'https://aka.doubaocdn.com/s/FMtrswOHnH', '{"type":"无线领夹","range":"250m","battery":"6小时","weight":"32g"}', 1, 198),
(3, 14, 'Hollyland Lark M1 无线麦克风', 'Hollyland', 'Lark M1', '入门无线领夹麦，200米传输，即插即用，高性价比', 699.00, 899.00, 50, 'https://aka.doubaocdn.com/s/C5ZdUU17TJ', '{"type":"无线领夹","range":"200m","battery":"8小时","weight":"26g"}', 1, 345),

-- ===== 电池电源 3个 =====
(3, 12, 'Sony NP-FZ100 原装电池', 'Sony', 'NP-FZ100', '2280mAh大容量电池，兼容A7M4/A7R5/A9III等', 499.00, 599.00, 100, 'https://aka.doubaocdn.com/s/u8oBD83VmJ', '{"capacity":"2280mAh","voltage":"7.2V","type":"锂电池","compatible":"A7M4/A7R5/A9III"}', 1, 456),
(3, 12, 'Canon BG-R10 电池手柄', 'Canon', 'BG-R10', 'R5/R6专用电池手柄，竖拍控制，双电池续航加倍', 1599.00, 1999.00, 25, 'https://aka.doubaocdn.com/s/UpLQEBXNFf', '{"compatible":"R5/R6/R5C/R6II","battery":"2xLP-E6NH","type":"电池手柄","weight":"370g"}', 1, 89),
(3, 12, 'Nikon EN-EL15c 原装电池', 'Nikon', 'EN-EL15c', '2280mAh锂电池，兼容Z5/Z6/Z7/Z8等Z系列', 399.00, 499.00, 80, 'https://aka.doubaocdn.com/s/IRH7Zo4ShU', '{"capacity":"2280mAh","voltage":"7.0V","type":"锂电池","compatible":"Z5/Z6II/Z7II/Z8"}', 1, 234),

-- ===== 监视器 1个 =====
(3, 18, 'Atomos Ninja V 监视器记录仪', 'Atomos', 'Ninja V', '5英寸HDR监视器记录仪，ProRes RAW录制，1000尼特亮度', 3999.00, 4699.00, 15, 'https://aka.doubaocdn.com/s/hp444hWIJ6', '{"screen":"5英寸","brightness":"1000nit","resolution":"1920x1080","recording":"ProRes RAW"}', 1, 78),

-- ===== 背带快挂 2个 =====
(3, 16, 'BlackRapid 相机背带', 'BlackRapid', 'Sport Breathe', '斜挎式相机背带，减震设计，快速拍摄，户外摄影', 399.00, 499.00, 45, 'https://aka.doubaocdn.com/s/l0Wcx4vPRN', '{"type":"斜挎背带","material":"尼龙","width":"5cm","weight":"150g"}', 1, 167),
(3, 16, 'Peak Design Capture Clip 快挂', 'Peak Design', 'CC-S-3', '背包带快挂系统，Arca快装板，秒取秒放，户外徒步', 499.00, 599.00, 55, 'https://aka.doubaocdn.com/s/z8ZifjlmaR', '{"type":"快挂夹","mount":"Arca","material":"铝合金","weight":"84g"}', 1, 278),

-- ===== 清洁养护 1个 =====
(3, 17, 'LensPen 镜头清洁笔套装', 'LensPen', 'Original', '碳粉清洁笔+气吹+清洁布，镜头滤镜快速清洁，便携', 99.00, 149.00, 120, 'https://aka.doubaocdn.com/s/6pSlOBowbh', '{"type":"清洁套装","includes":"清洁笔+气吹+布","battery":"无需","weight":"50g"}', 1, 567),

-- ===== 兔笼配件 1个 =====
(3, 19, 'SmallRig 相机兔笼', 'SmallRig', 'Black Mamba Cage', '适用于Canon R5/R6，铝合金兔笼，多阿莱定位孔，扩展配件', 599.00, 799.00, 35, 'https://aka.doubaocdn.com/s/X1sBeNPCU3', '{"compatible":"R5/R6","material":"铝合金","mount":"阿莱/1/4螺孔","weight":"230g"}', 1, 134),

-- ===== 灯光配件 1个 =====
(3, 15, 'Aputure Light Dome III 柔光箱', 'Aputure', 'Light Dome III', '90cm抛物线柔光箱，快装设计，保荣卡口，含网格', 899.00, 1099.00, 30, 'https://aka.doubaocdn.com/s/tLpCVIgIXv', '{"size":"90cm","type":"抛物线柔光箱","mount":"保荣口","includes":"柔光布+网格"}', 1, 178);

-- 更新轮播图（B&H风格：产品图+促销文案）
DELETE FROM carousel;
INSERT INTO carousel (title, image_url, link_url, sort_order, status) VALUES
('Sony A9 III 全局快门旗舰', 'https://aka.doubaocdn.com/s/gGoPVRGkkO', '/product/45', 1, 1),
('Canon EOS R5 专业之选', 'https://aka.doubaocdn.com/s/ldCyeBUwH6', '/product/12', 2, 1),
('DJI Mavic 3 Pro 航拍旗舰', 'https://aka.doubaocdn.com/s/spk3AiVLZ1', '/product/116', 3, 1),
('Leica Q3 德系精工', 'https://aka.doubaocdn.com/s/yZIxKUjWow', '/product/57', 4, 1),
('Sony FE 70-200mm GM II', 'https://aka.doubaocdn.com/s/lKUVr2sw0T', '/product/68', 5, 1);

SET FOREIGN_KEY_CHECKS = 1;




