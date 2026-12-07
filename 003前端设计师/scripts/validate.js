/* ==========================================================================
 * scripts/validate.js — 数据逻辑护栏校验（无浏览器环境）
 *
 * 用法：node scripts/validate.js
 *
 * data.js 在加载时即执行全部校验护栏（时间线乱序 / 风险标签与配额不符 /
 * 延迟原因缺失等会直接抛错退出），本脚本再打印汇总结果供人工核对。
 * ========================================================================== */
'use strict';

const path = require('path');
const d = require(path.join(__dirname, '..', 'assets', 'js', 'data.js'));

const risks = {};
d.ORDERS.forEach(o => { risks[o._cls.risk] = (risks[o._cls.risk] || 0) + 1; });

const stageDist = {};
d.STAGES.forEach(s => { stageDist[s] = d.ORDERS.filter(o => o._cls.currentStage === s).length; });

const summary = {
  total: d.ORDERS.length,
  suppliers: d.SUPPLIERS.length,
  stages: d.STAGES,
  risks,
  stageDist,
  stageAvg: d.STAGE_AVG
};

console.log(JSON.stringify(summary, null, 2));

// 基本断言：总量与结构符合 PRD 7.1（150 单 = 50 在途 + 100 已完成）
const inTransit = d.ORDERS.filter(o => !o._cls.isCompleted).length;
const completed = d.ORDERS.length - inTransit;
if (d.ORDERS.length !== 150 || inTransit !== 50 || completed !== 100) {
  throw new Error(`Sample size mismatch: total=${d.ORDERS.length}, inTransit=${inTransit}, completed=${completed}`);
}
console.log(`\n✔ 校验通过：共 ${d.ORDERS.length} 单（在途 ${inTransit} / 已完成 ${completed}），风险分布 ${JSON.stringify(risks)}`);
