# Chat App (Spring Boot + Flutter)

本项目包含后端（Spring Boot 3 + MyBatis Plus + Redis + MySQL）与 Flutter 前端（iOS/Android）。

## 目录结构

```
chat-app-with-skills/
  backend/          # Spring Boot 后端
  flutter/          # Flutter App
  docker-compose.yml
  scripts/          # 本地启动脚本
  data/             # 本地数据库/缓存持久化目录
```

## 本地依赖

- JDK 21
- Docker / Docker Compose
- Flutter（含 iOS 工具链）
- Xcode（iOS 真机调试）

## 启动基础设施（MySQL + Redis）

```bash
cd chat-app-with-skills
./scripts/local-up.sh
```

> 如果端口未暴露，请确保在项目根目录执行，并用 `docker compose ps` 查看 3306/6379 映射。

## 后端启动

```bash
cd backend
./mvnw spring-boot:run
```

默认端口：`http://localhost:8080`

健康检查：
```
GET /actuator/health
```

## Flutter 启动（开发模式）

```bash
cd flutter
flutter pub get
flutter run
```

> iOS 真机调试需配置签名与设备权限（相机/相册/网络）。

## 部署流程（简化版）

### 1) 基础设施
- **MySQL** 与 **Redis** 使用 `docker-compose.yml` 启动
- 本地数据持久化目录：`data/`

### 2) 后端打包与运行
```bash
cd backend
./mvnw clean package -DskipTests
java -jar target/chat-backend.jar
```

### 3) 前端打包
```bash
cd flutter
flutter build apk
flutter build ios
```

> iOS 打包需要 Xcode 签名与证书配置。

## 功能列表

- 账号体系：手机号/邮箱 + 密码/验证码登录
- 设备管理：多端在线、设备撤销
- 聊天：单聊/群聊、ACK/重试、已读/未读、撤回
- 朋友圈：图片发布、点赞、评论、详情页
- 好友：添加好友、二维码扫码添加、好友列表
- 个人中心：头像/昵称/地区/简介编辑
- 媒体：图片压缩/裁剪 + 原图保留

## 接口文档索引

- `API_CONTRACTS.md`：接口约定与结构
- `ARCHITECTURE.md`：整体架构说明
- `SOCIAL_FEED.md`：朋友圈相关逻辑
- `REALTIME_MESSAGING.md`：消息与实时通信
- `AUTH_DEVICE_SESSION.md`：登录与设备会话
- `MEDIA_STORAGE.md`：媒体存储策略
- `TEST_PLAN.md`：测试计划与覆盖

## 常见问题

### 1) Docker 端口未暴露
- 确认在项目根目录执行 `docker compose up -d`
- 用 `docker compose ps` 查看 `0.0.0.0:3306` / `0.0.0.0:6379`

### 2) iOS 调试卡住 / Xcode 启动慢
- 关闭 Xcode 后重跑 `flutter run`
- 必要时 `flutter clean` 再运行

### 3) 友情提示（WS 实时）
- 好友申请与通过会通过 WS 实时推送
- 消息支持 ACK / 已读 / 撤回

## 端口与地址

- 后端：`http://localhost:8080`
- MySQL：`localhost:3306`
- Redis：`localhost:6379`

## 其他

- 媒体文件默认存储目录：`/data/media`（可在 `application.yml` 调整）
- 需要真机访问后端时，请使用局域网 IP（例如 `http://192.168.1.8:8080`）
