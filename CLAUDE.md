# CLAUDE.md

本文件为 Claude Code（claude.ai/code）在本仓库中工作时提供指导。

## 项目形态

本仓库是"订单履约跟踪看板"的协作工作区，按角色分工为三个目录：

| 目录 | 角色 | 内容 | 地位 |
|---|---|---|---|
| `001产品经理/` | 产品 | `订单履约跟踪看板-PRD-产品经理.md`（v1.1.0） | **需求与口径的唯一事实来源**（第 4 章口径定义、第 5 章功能需求；9.2 有交接导读） |
| `002产品UI原型(美术设计)/` | UI 美术 | `看板-方案1-美工设计.html`（单文件，Tailwind CDN，功能完整） | 视觉探索稿，仅供参考，不再迭代 |
| `003前端设计师/` | 前端 | 多文件静态工程 + 登录页（见下） | **当前活跃交付物，所有功能开发在此进行** |
| `004数据库脚本/` | DBA | MySQL 8.4 建库脚本 + 种子数据 + 口径查询（Docker 容器 `fulfillment-mysql`，端口 3307，库名 `fulfillment`；V1.1 新增 users 用户表） | v1.1 真实数据接入的库表基座；种子数据与前端 `data.js` 同源（`node tools/export_seed.js` 重新导出） |
| `005后端工程师/` | 后端 | Node.js + Express + mysql2 原生 SQL（`npm start`，端口 3000） | REST API（`/api/orders`）+ 托管前端页面；连接配置在 `.env` |

`003前端设计师/` 的结构与修改约定详见其 `README.md`，要点：

- `index.html` + `login.html` + `assets/css/{tokens,main}.css` + `assets/js/{data,app}.js`，无构建、无外部依赖（无 CDN / 网络字体 / 图标库）。页面需经 005 托管访问并登录；`file://` 直开只会显示登录提示遮罩。
- 视觉规范来自 `003前端设计师/design/DESIGN.md`（Stitch「Fulfillment Command」），stitch 原始静态原型也归档在 `design/` 下。
- 修改看板功能时改 `003`；不要去改 `002` 的美术稿。

## 常用命令

启动完整应用（前端 + API + 数据库，推荐方式）：

```powershell
docker start fulfillment-mysql          # 数据库（若已在运行会提示，无碍）
cd .\005后端工程师; npm start           # 然后浏览器打开 http://localhost:3000/
```

单独打开前端（无后端、无登录会话时只显示提示遮罩，不展示业务数据）：

```powershell
start .\003前端设计师\index.html
```

数据逻辑校验（无浏览器环境，data.js 加载时即执行护栏校验，随后打印汇总）：

```powershell
node .\003前端设计师\scripts\validate.js
```

当前仓库没有 lint、build 或单元测试命令。

## 架构与数据流（003 工程）

- `assets/js/data.js`：纯数据逻辑，无 DOM 依赖，可被 Node 直接 require。
  - 数据源 API 优先：请求 `/api/orders` 读 MySQL（PRD 7.2 契约）；2.5 秒超时、接口失败或数据未过护栏时回退内置模拟数据，副标题显示实际数据源。
  - 常量字典：`STAGES`（六环节）、`DELAY_REASONS`（七类原因 + 建议动作）、`RISK_META`（六类风险的文案/图标/色阶）、`SUPPLIERS`、`ITEMS`。
  - `generateOrders()` 生成确定性 150 单（50 在途 + 100 已完成，固定种子，日期以打开当日回推）。
  - `STAGE_AVG` 各环节历史滞留均值（预警滞留阈值基线）。
  - 派生字段在加载时统一计算并挂到 `o._cls`（当前环节、滞留 `dwellDays`、在途时长 `transitDays`、超期天数、风险类别）；校验护栏（时间线乱序、误期单缺原因、风险标签与配额不符）直接抛错。
  - `isOverdueAtDate()` 是历史"仍处超期"口径的统一函数，趋势图、KPI 环比、迷你趋势线共用。
- `assets/js/app.js`：IIFE，状态与渲染。
  - 启动门禁：先请求 `/api/auth/me` 验证 httpOnly Cookie 会话，通过后才取数、渲染并移除全屏遮罩；`file://` 直开或后端离线只显示提示，不渲染数据（PRD 5.12）。退出登录调 `/api/auth/logout`。
  - `state` 保存筛选（日期字段/快捷区间/起止日期、四个多选 Set、关键词、各数值区间含 `transitMin`）、排序（`sortKey/sortDir`）、主题、各卡片图⇄表视图（`viewTable`）。
  - `getFilteredOrders()` 由 `state` 生成当前切片；`renderAll()` 用切片重绘 KPI / 链路 / 三联分析 / 趋势 / 明细表，并把切片存入 `lastSlice` 供排序与 resize 重绘复用。
  - 多选下拉由 `MULTI_CONFIGS` 驱动；数值筛选绑定在 `numBindings`；两者是新增筛选条件的挂点。
  - 主题三态循环（auto/light/dark）写入 `<html data-theme>`，持久化 key：`fulfillment_theme_mode`。
- 明细表"超期/剩余"排序语义：误期单（含曾超期完成）按超期天数在前，在途未超期按剩余天数升序居中，按时完成单垫底（`getSortValue` 中的分段取值，勿改回单纯 `-remainDays`，否则历史完成单会排到最前）。

## 修改指导

- 保持无构建、零外部依赖的约束；除非用户明确要求，不引入框架、打包器或 CDN 资源。
- 业务口径（环节顺序、风险词汇、阈值规则）以 PRD 第 4 章为准；调整业务规则时同步修改 `data.js` 的分类逻辑与 `scripts/validate.js` 的预期，并回写 PRD。
- 新增指标/图表时，从传入渲染函数的当前筛选切片派生数据，不要直接读全局 `ORDERS`。
- 新增筛选条件需同步四处：`state` 默认值、`getFilteredOrders()`、重置逻辑、事件绑定（`MULTI_CONFIGS` 或 `numBindings`）。
- 新增视觉样式优先使用 `tokens.css` 中已有令牌；新增颜色需同时给出明暗两套值。
- 修改后跑 `node .\003前端设计师\scripts\validate.js`；涉及交互时可用 Playwright（本机用 `channel="msedge"` 走系统 Edge，无需下载 Chromium）做冒烟验证。
