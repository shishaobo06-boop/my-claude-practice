# CLAUDE.md

本文件为 Claude Code（claude.ai/code）在本仓库中工作时提供指导。

## 项目形态

当前仓库只有一个交付物：`订单履约跟踪看板.html`。它是一个自包含的静态看板页面，CSS 和 JavaScript 都内联在同一个 HTML 文件中。仓库里没有构建系统、包管理清单、测试运行器、后端服务或外部数据源配置。

请把这个 HTML 文件同时视为看板功能的实现文件和当前行为的事实来源。

## 常用命令

本地打开看板：

```powershell
start .\订单履约跟踪看板.html
```

用 Node 运行内置的数据生成校验。该命令会提取内联脚本，执行其中纯数据/校验逻辑，并打印汇总结果。它不需要浏览器，因为 DOM 初始化已被 `typeof document !== 'undefined'` 保护：

```powershell
node -e "const fs=require('fs'); const p='e:/claude_cangku/001/订单履约跟踪看板.html'; const html=fs.readFileSync(p,'utf8'); const m=html.match(/<script>([\s\S]*)<\/script>/); if(!m){throw new Error('script not found')} const fn=new Function(m[1]+'\nreturn {total:ORDERS.length, suppliers:SUPPLIERS.length, stages:STAGES, risks:ORDERS.reduce((a,o)=>(a[o._cls.risk]=(a[o._cls.risk]||0)+1,a),{}), stageAvg:STAGE_AVG};'); console.log(JSON.stringify(fn(),null,2));"
```

当前仓库没有单独的 lint、build 或单元测试命令。

## 架构与数据流

该文件是一个单页面应用，结构如下：

- 顶部 CSS 定义主题令牌、明暗模式作用域、布局、表格、弹窗、提示浮层和可访问性兜底样式。
- HTML body 定义页面骨架：页头、两行筛选区（常用筛选 + 高级筛选）、KPI 行、履约链路卡片、三个分析卡片、趋势卡片、明细表、弹窗和 tooltip。
- `<script>` 先从纯工具函数和数据逻辑开始，然后才进入 DOM 渲染代码。

核心数据流：

1. `genOrders()` 根据 `INFLIGHT_SPECS` 和每个供应商的已完成订单配额生成示例订单。
2. `computeStageAvg()` 计算每个环节的平均滞留天数。
3. `classifyOrder()` 为每个订单分配风险类别：`overdue`、`arrivedLate`、`warn`、`ok`、`doneOk` 或 `doneLate`。
4. `validateOrders()` 校验数据生成约束和预期风险标签。
5. `applyFilters()` 根据 `state` 生成当前筛选切片；它同时处理日期字段/范围、多选条件、数值范围和关键词搜索。
6. `renderAll()` 基于该切片重新渲染 KPI、图表、趋势和明细表。

重要实现细节：

- `TODAY` 是当前本地日期的零点。所有示例日期都以它为基准生成，因此指标会随打开页面的日期变化。
- 风险分类集中在 `classifyOrder()` 中，并依赖 `STAGE_AVG`；如果修改业务规则，通常需要同步更新 `classifyOrder()` 和 `validateOrders()`。
- `activeOverdueAt()` 是历史超期口径的统一计算函数，被 KPI 增减、迷你趋势线和趋势图共用。
- `state` 保存筛选条件、排序字段/方向、主题以及图/表视图切换状态。筛选状态包括：`preset/dateField/dateStart/dateEnd`、`suppliers/stages/risks/reasons` 多选数组、`overdueMin/overdueMax/remainMin/remainMax/dwellMin/transitMin/amountMin/amountMax` 数值范围，以及 `search`。大多数交互最终都会调用 `renderAll()`。其中 `dwellMin`（环节滞留）和 `transitMin`（在途时长，接单至今的天数）都只作用于在途订单，设置后已完成订单会被排除。
- 多选筛选由 `buildMs()` 生成 checkbox 下拉；空数组表示“全部”。`syncFilterControls()` 负责把 `state` 回写到日期、数字、多选和搜索控件。
- 履约链路图和供应商排行的点击筛选通过 `setStageFilter()` / `setSupplierFilter()` 切换多选数组，而不是设置单选值。
- `lastSlice` 会保留当前筛选结果，用于明细表排序和趋势图 resize 重绘。
- 弹窗由 `openModal()` 填充，展示字段与明细表使用同一套派生数据。

## 修改指导

修改看板时：

- 除非用户明确要求引入框架、打包器或后端，否则保持单文件、无构建的约束。
- 除非需求本身要调整业务模型，否则保留现有风险词汇和环节顺序。
- 如果修改数据生成规则，需要在同一次改动中更新 `validateOrders()` 的校验预期。
- 如果新增指标或图表，优先基于传入渲染函数的当前筛选 `slice` 派生数据，而不是直接读取全局 `ORDERS`。
- 新增筛选条件时，通常需要同时改四处：`state` 默认值、`applyFilters()`、`syncFilterControls()`、`init()` 中的控件事件或多选构建。
- 如果筛选条件会影响图表行高亮，同步检查 `renderPipeline()` / `renderSuppliers()` 中的 active 判断。
- 新增交互时，保持与现有模式一致：图/表视图切换、筛选同步、键盘操作和弹窗行为都应沿用当前实现方式。
