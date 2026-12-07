# 005 后端工程师 · 履约看板 API

订单履约跟踪看板的后端服务（PRD 8.1 v1.1 真实数据接入）：
从 `004` 的 MySQL 库（Docker 容器 `fulfillment-mysql`）读取订单数据，
以 REST API 提供给前端，并直接托管前端看板页面。

## 技术栈

Node.js + Express + mysql2（原生 SQL）+ dotenv

## 目录结构

```
005后端工程师/
├── src/
│   ├── server.js          # 入口：CORS、路由挂载、静态托管前端、统一错误处理
│   ├── db.js              # MySQL 连接池（配置来自 .env）
│   └── routes/orders.js   # 订单查询接口（PRD 7.2 字段契约）
├── .env                   # 数据库连接配置（不进版本库）
├── .env.example           # 配置模板
└── package.json
```

## 启动

前置条件：Docker 容器 `fulfillment-mysql` 在运行（`docker start fulfillment-mysql`）。

```powershell
cd 005后端工程师
npm install     # 首次
npm start       # 启动；开发时用 npm run dev（改代码自动重启）
```

启动后：

| 地址 | 内容 |
|---|---|
| http://localhost:3000/ | 看板页面（前端由本服务托管，数据来自 MySQL；未登录自动跳登录页） |
| http://localhost:3000/login.html | 登录 / 注册页 |
| http://localhost:3000/api/health | 健康检查（服务 + 数据库连通性，无需登录） |
| POST /api/auth/register | 注册：{username, password, displayName?} → {token, user} |
| POST /api/auth/login | 登录 → {token, user} |
| GET /api/auth/me | 校验 token，返回当前用户 |
| GET /api/orders | 全部订单 + 环节时间线（**需登录**） |
| GET /api/orders/:id | 单笔订单详情（**需登录**） |

## 登录鉴权设计

- 密码用 **bcrypt** 哈希存储（`users` 表，见 004 的 `V1.1__add_users.sql`），绝不存明文；
  登录时"用户不存在"与"密码错误"返回同一提示，防用户名枚举。
- 登录成功签发 **JWT**（12 小时过期，密钥在 `.env` 的 `JWT_SECRET`），通过
  **httpOnly Cookie**（`fulfillment_token`，SameSite=Lax）下发：JS 读不到、防 XSS 窃取、
  浏览器自动携带；响应体同时返回 token 字段，方便 curl/Postman 用 `Bearer` 调试。
- **两道门禁**：
  1. 页面级——`GET /` 与 `/index.html` 由服务端校验 cookie，未登录 302 跳登录页，
     看板 HTML 源码都不下发（`server.js` 的页面守卫，先于静态托管命中）；
  2. 接口级——`/api/orders*` 由 `src/middleware/auth.js` 鉴权，未登录一律 401。
- 前端另有第三道兜底：index.html 内置全屏验证遮罩，未通过 `/api/auth/me` 验证前
  不渲染任何业务数据；file:// 直开、后端离线等场景一律显示提示、不放行数据。
- 退出登录：`POST /api/auth/logout` 清除 cookie。

## 接口设计约定

- **只返回原始字段**（camelCase，对齐 PRD 7.2），派生口径（风险/滞留/超期天数）
  由前端按 PRD 第 4 章计算——口径唯一出处，后端不重复实现。
- 日期在 SQL 层格式化为 `YYYY-MM-DD` 字符串，避免时区歧义。
- DECIMAL 金额 CAST 为数字返回（mysql2 默认返回字符串）。
- SQL 全部用参数占位符（`?`），杜绝 SQL 注入。
- 错误统一处理：SQL 异常返回 `{ error, detail }`，不裸奔堆栈。

## 前端取数逻辑（003 侧）

看板页面加载时优先请求 `/api/orders`（file:// 双击打开时指向 `http://127.0.0.1:3000`），
2.5 秒超时或数据未通过校验护栏时自动回退到内置模拟数据；
当前数据源显示在页面副标题中。

> 注意：数据库种子数据的日期以灌库当日（2026-12-06）为基准，是**固定历史**；
> 内置模拟数据则每天相对"今天"重新生成。因此 API 模式下的超期数字会随日期推移
> 自然增长（订单放着不管就会超期），这是真实数据的正常表现。
> 想重置：`cd ../004数据库脚本` → `node tools/export_seed.js` → 重灌种子。

## 验证状态

- [x] `/api/health`、`/api/orders`（150 单 + 743 段时间线）、`/api/orders/:id` 实测通过
- [x] 看板页面经 Express 托管后端到端验证：副标题显示"MySQL 数据库（API 实时读取 150 单）"，筛选/弹窗正常，无控制台报错
- [x] API 不可用时自动回退模拟数据（双击 file:// 场景）
