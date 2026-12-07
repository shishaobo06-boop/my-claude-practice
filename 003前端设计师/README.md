# 商城交易订单履约执行跟踪看板 · 前端工程

依据 `../001产品经理/订单履约跟踪看板-PRD-产品经理.md`（v1.1.0）实现的可交互看板，
视觉规范来自 `design/DESIGN.md`（Stitch「Fulfillment Command」设计系统）。
数据由 `../005后端工程师/` 的 Express 服务从 MySQL（`../004数据库脚本/`）读取后提供。

## 目录结构

```
003前端设计师/
├── index.html              # 看板页面（语义化 HTML + 内联 SVG 图标雪碧 + 登录验证遮罩）
├── login.html              # 登录 / 注册页（双页签，cookie 会话）
├── assets/
│   ├── css/
│   │   ├── tokens.css      # 设计令牌：色板 / 字体 / 圆角 / 间距，明暗双主题
│   │   └── main.css        # 布局与组件样式（含登录页与验证遮罩）
│   └── js/
│       ├── data.js         # 字典、模拟数据生成、API 取数（失败回退）、PRD 第 4 章口径与校验护栏
│       └── app.js          # 登录校验、状态管理、筛选、渲染、详情弹窗、主题切换、退出登录
├── scripts/
│   └── validate.js         # Node 数据逻辑校验（无浏览器环境）
└── design/                 # 设计资产（只读参考，不参与运行）
    ├── DESIGN.md           # Stitch 设计系统规范
    ├── screen.png          # Stitch 原型截图
    └── stitch-prototype.html  # Stitch 原始静态原型（已被 index.html 取代）
```

## 运行方式

**推荐：通过后端服务访问（数据来自 MySQL）**

```powershell
docker start fulfillment-mysql
cd ..\005后端工程师
npm start                    # 打开 http://localhost:3000/
```

未登录会自动 302 到 `http://localhost:3000/login.html`；注册/登录成功后才可查看看板。

**数据逻辑校验（无浏览器环境）**

```powershell
node scripts\validate.js
```

data.js 加载时即执行护栏校验（时间线乱序、风险标签与配额不符、延迟原因缺失等直接抛错），
脚本随后打印订单总量、风险分布、环节均值等汇总。

> 直接双击 `index.html`（file://）无法验证登录会话，只会显示提示遮罩、不渲染业务数据。
> 内置模拟数据仅作为 API 不可用时的自动兜底（PRD 7.1）。

## 技术约定

- **零依赖**：不引用 CDN / 外部字体 / 图标库；图标为内联 SVG symbol，字体走系统栈
  （Inter / PingFang SC / Microsoft YaHei）。
- **经典脚本，无模块打包**：`data.js` 顶层的 `const` 对后加载的 `app.js` 可见；
  `data.js` 不触碰 DOM，可被 Node 直接 require（validate.js 即如此工作）。
- **数据源**：页面加载时请求 `/api/orders`（PRD 7.2 契约），2.5 秒超时或数据未通过护栏时
  自动回退内置模拟数据；副标题显示当前数据源。
- **鉴权**：登录 cookie 由服务端种下（httpOnly，JS 不可读）；看板启动先请求 `/api/auth/me`，
  通过前不渲染任何业务数据；退出登录调用 `/api/auth/logout`。
- **主题**：`auto → light → dark` 三态循环（PRD 5.11），写入 `<html data-theme>`，
  选择持久化于 localStorage（key：`fulfillment_theme_mode`）。
- **口径唯一**：当前环节 / 滞留天数 / 在途时长 / 超期天数 / 风险类别等派生字段一律由
  `data.js` 按 PRD 第 4 章计算，UI 层与后端都不做二次推导。
- **筛选联动**：所有筛选状态集中于 `app.js` 的 `state`；任何变化都经 `renderAll()`
  用当前切片重绘全页。新增筛选条件时需同步修改四处：`state` 默认值、
  `getFilteredOrders()`、重置逻辑、`init` 事件绑定（或 `MULTI_CONFIGS` / `numBindings`）。
- **修改业务规则时**：同步更新 `data.js` 的分类逻辑与 `scripts/validate.js` 的预期，并回写 PRD。

## 与 PRD 的对照

已实现 PRD 第 5 章全部 v1.0 功能、v1.0.1 的「在途时长 ≥」筛选，以及 v1.1 的
注册登录与访问控制（5.12）、真实数据接入与模拟兜底（7.1）。
