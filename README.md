# 镜界摄影器材销售网站

### [👉 点击预览（免费静态演示版，随时可访问）：https://uonono567.github.io/BISHE/](https://uonono567.github.io/BISHE/)

### [在线预览（完整后端版，含真实数据库）：https://bishe-production.up.railway.app](https://bishe-production.up.railway.app)

演示账号：买家 `buyer` / `123456`，商户 `merchant` / `123456`，管理员 `admin` / `123456`

> 静态演示版把前端打包成纯静态站点，商品、订单、购物车等数据来自本地内置数据集，无需服务器即可完整走通三种角色的操作流程。

基于 Spring Boot + Vue 3 的摄影器材在线销售平台，包含买家、商户、管理员三种角色，覆盖商品浏览、购物车、订单、评价、退货、商户经营和平台管理等完整业务流程。

## 页面展示

![商城首页](docs/images/home.png)

![首页完整预览](docs/images/home-full.png)

## 技术栈

| 层级 | 技术 |
|---|---|
| 后端 | Java 8、Spring Boot 2.7、Spring Security、MyBatis-Plus |
| 数据库 | MySQL 8.0 |
| 认证 | JWT、BCrypt |
| 前端 | Vue 3、Vite、Vue Router、Pinia |
| UI | Element Plus、Axios |

## 主要功能

### 买家端

- 注册登录、个人信息与收货地址管理
- 商品分类、搜索、排序、详情浏览
- 购物车、立即购买、订单结算
- 模拟支付、取消订单、确认收货
- 商品评价、退货申请、留言反馈

### 商户端

- 商户注册与管理员审核
- 店铺资料维护
- 商品新增、编辑、删除、上下架
- 订单查看与发货、退货审核
- 评价回复、销售数据概览

### 管理员端

- 用户与商户管理、密码重置、账号状态管理
- 商品分类、轮播图、公告管理
- 留言回复与删除
- 全平台商品查看

## 项目亮点

- 使用 Spring Security + JWT 实现买家、商户、管理员三级接口权限隔离
- 使用 BCrypt 保存用户密码，避免明文存储
- 下单、取消订单等关键流程使用数据库事务
- 使用 MyBatis-Plus 简化数据访问，并支持逻辑删除
- 前后端分离开发，前端通过 Vite 代理联调后端接口
- 首页包含动态轮播、分类导航、公告、促销专区、热销排行和夏日大连主题动画

## 项目结构

```text
BISHE/
├── backend/
│   ├── src/main/java/com/jingjie/
│   │   ├── common/
│   │   ├── config/
│   │   ├── controller/
│   │   ├── entity/
│   │   ├── mapper/
│   │   └── security/
│   ├── src/main/resources/
│   │   ├── application.yml
│   │   └── application-local.yml.example
│   ├── uploads/
│   └── pom.xml
├── frontend/
│   ├── public/
│   ├── src/
│   │   ├── api/
│   │   ├── layout/
│   │   ├── router/
│   │   ├── store/
│   │   ├── utils/
│   │   └── views/
│   ├── package.json
│   └── vite.config.js
├── docs/images/
└── sql/
    ├── jingjie.sql
    └── update_100_products.sql
```

## 本地启动

### 环境要求

- JDK 8 或更高版本
- Maven 3.8 或更高版本
- Node.js 18 或更高版本
- MySQL 8.0

### 1. 初始化数据库

在项目根目录执行：

```bash
mysql -u root -p < sql/jingjie.sql
mysql -u root -p < sql/update_100_products.sql
```

数据库名称为 `jingjie_camera`。增量脚本包含额外分类与商品数据，重复执行可能产生重复数据。

### 2. 配置本地私密信息

进入 `backend/src/main/resources`，复制示例配置：

```powershell
Copy-Item application-local.yml.example application-local.yml
```

编辑 `application-local.yml`：

```yaml
spring:
  datasource:
    username: root
    password: your_mysql_password

jwt:
  secret: replace_with_a_random_secret_at_least_32_characters
```

`application-local.yml` 已被 `.gitignore` 忽略，不会提交到 GitHub。也可以通过 `DB_PASSWORD`、`JWT_SECRET` 等环境变量提供配置。

### 3. 启动后端

```bash
cd backend
mvn spring-boot:run
```

后端地址：`http://localhost:8081`

### 4. 启动前端

```bash
cd frontend
npm install
npm run dev
```

前端地址：`http://localhost:5173`

前端已将 `/api` 和 `/uploads` 代理到 `http://localhost:8081`。

### 5. 构建前端

```bash
cd frontend
npm run build
```

### 6. 构建免费静态演示版（GitHub Pages）

静态演示版把前端打包成纯静态站点，接口请求由前端内置的演示数据层接管，数据保存在浏览器 localStorage 中，无需后端与数据库。

```powershell
cd frontend
$env:VITE_DEMO='1'
$env:VITE_BASE='/BISHE/'
npm run build:demo
```

产物位于 `frontend/dist-demo/`，将其内容推送到仓库的 `gh-pages` 分支后，即可通过 https://uonono567.github.io/BISHE/ 访问。

如需从本地数据库重新导出演示数据，可在项目根目录执行 `node demo/export-demo-data.cjs`（依赖本机已启动的 MySQL 数据源）。

## 测试账号

| 角色 | 用户名 | 密码 |
|---|---|---|
| 管理员 | admin | 123456 |
| 买家 | buyer | 123456 |
| 商户 | merchant | 123456 |

以上账号仅用于本地演示。商户注册后需要管理员审核才能登录。

## 接口划分

| 接口前缀 | 用途 | 权限 |
|---|---|---|
| `/api/auth/**` | 登录与注册 | 公开 |
| `/api/public/**` | 首页、商品、分类、公告 | 公开 |
| `/api/buyer/**` | 买家业务 | BUYER |
| `/api/merchant/**` | 商户业务 | MERCHANT |
| `/api/admin/**` | 平台管理 | ADMIN |

## 项目说明

本项目用于课程设计与个人作品展示。支付流程为模拟业务流转，未接入真实第三方支付。上传图片和演示数据仅用于本地开发与页面展示。
