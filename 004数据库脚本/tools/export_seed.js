/* ==========================================================================
 * tools/export_seed.js — 种子数据导出工具
 *
 * 用法：node tools/export_seed.js
 *
 * 直接读取前端工程的数据模块（003前端设计师/assets/js/data.js），
 * 把同一份确定性 150 单模拟数据导出为 MySQL INSERT 脚本
 * （seed/V1.0__seed_data.sql），保证「看板页面显示的」与「数据库存的」
 * 完全一致，将来 v1.1 切换真实数据源时数字不会跳变。
 *
 * 注意：data.js 的日期以运行当日为基准回推，因此每次重新导出，
 * 种子数据的日期都会平移到当天。重新导出后需重新灌库。
 * ========================================================================== */
'use strict';

const path = require('path');
const fs = require('fs');

const d = require(path.join(__dirname, '..', '..', '003前端设计师', 'assets', 'js', 'data.js'));

const esc = v => (v === null || v === undefined)
  ? 'NULL'
  : `'${String(v).replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`;
const dt = v => (v ? `'${d.fmtDate(v)}'` : 'NULL');

const lines = [];
lines.push('-- ============================================================================');
lines.push('-- V1.0__seed_data.sql — 种子数据（150 单：50 在途 + 100 已完成）');
lines.push('-- 本文件由 tools/export_seed.js 自动生成，请勿手工修改。');
lines.push(`-- 生成基准日：${d.fmtDate(d.TODAY)}（所有日期以该日为"今天"回推）`);
lines.push('-- ============================================================================');
lines.push('');
lines.push('USE fulfillment;');
lines.push('SET NAMES utf8mb4;');
lines.push('');

// 供应商（显式指定 id，保证 orders.supplier_id 稳定）
lines.push('-- 供应商（PRD 7.1：10 家）');
d.SUPPLIERS.forEach((s, i) => {
  lines.push(`INSERT INTO suppliers (id, name) VALUES (${i + 1}, ${esc(s)});`);
});
lines.push('');

// 延迟原因字典
lines.push('-- 延迟原因字典（PRD 4.3：七类原因 + 所属环节 + 建议动作）');
Object.entries(d.DELAY_REASONS).forEach(([reason, meta]) => {
  lines.push(`INSERT INTO delay_reason_dict (reason, stage, suggested_action) VALUES (${esc(reason)}, ${esc(meta.stage)}, ${esc(meta.action)});`);
});
lines.push('');

// 订单主表
lines.push('-- 订单主表（PRD 7.2 字段契约；派生口径不入库，由应用层计算）');
d.ORDERS.forEach(o => {
  const sid = d.SUPPLIERS.indexOf(o.supplier) + 1;
  lines.push(
    'INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES (' +
    [esc(o.orderId), sid, esc(o.item), o.amount.toFixed(2),
     dt(o.orderDate), dt(o.acceptDate), dt(o.plannedArrivalDate),
     dt(o.actualArrivalDate), dt(o.completedTs), esc(o.delayReason)].join(', ') +
    ');'
  );
});
lines.push('');

// 环节时间线（批量插入，每 100 行一条 INSERT）
lines.push('-- 环节时间线（PRD 7.2 stageHistory；按环节顺序插入，id 自增即时间线顺序）');
const histRows = [];
d.ORDERS.forEach(o => {
  o.stageHistory.forEach(h => {
    histRows.push(`  (${esc(o.orderId)}, ${esc(h.stage)}, ${dt(h.ts)})`);
  });
});
for (let i = 0; i < histRows.length; i += 100) {
  lines.push('INSERT INTO order_stage_history (order_id, stage, stage_ts) VALUES');
  lines.push(histRows.slice(i, i + 100).join(',\n') + ';');
}
lines.push('');

const outPath = path.join(__dirname, '..', 'seed', 'V1.0__seed_data.sql');
fs.mkdirSync(path.dirname(outPath), { recursive: true });
fs.writeFileSync(outPath, lines.join('\n'), 'utf8');
console.log(`✔ 已导出 ${path.relative(process.cwd(), outPath)}`);
console.log(`  订单 ${d.ORDERS.length} 条，环节记录 ${histRows.length} 条，供应商 ${d.SUPPLIERS.length} 家，原因字典 ${Object.keys(d.DELAY_REASONS).length} 条`);
